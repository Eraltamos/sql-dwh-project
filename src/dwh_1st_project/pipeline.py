from __future__ import annotations

import logging
import sys
import time
import uuid
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

import duckdb
from dbt.cli.main import dbtRunner, dbtRunnerResult
from dbt.contracts.results import RunExecutionResult

ROOT_DIR = Path(__file__).resolve().parents[2]
DB_PATH = ROOT_DIR / "data_warehouse.duckdb"

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)-8s | %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
)
logger = logging.getLogger("dwh_pipeline")


def _persist_audit_log(
    run_id: str,
    command: str,
    started_at: datetime,
    duration_sec: float,
    success: bool,
    node_results: list[Any],
    error_message: str | None,
) -> None:
    """Registra telemetría de ejecución y errores en meta.pipeline_runs."""
    con = duckdb.connect(str(DB_PATH))
    try:
        con.execute("CREATE SCHEMA IF NOT EXISTS meta;")
        con.execute(
            """
            CREATE TABLE IF NOT EXISTS meta.pipeline_runs (
                run_id          VARCHAR,
                command         VARCHAR,
                node_id         VARCHAR,
                status          VARCHAR,
                execution_sec   DOUBLE,
                started_at      TIMESTAMP,
                error_message   VARCHAR
            );
            """
        )

        if node_results:
            for item in node_results:
                node = getattr(item, "node", None)
                node_id = getattr(node, "unique_id", "unknown")
                status = str(getattr(item, "status", "unknown"))
                exec_time = float(getattr(item, "execution_time", 0.0))
                msg = getattr(item, "message", None)
                con.execute(
                    "INSERT INTO meta.pipeline_runs VALUES (?, ?, ?, ?, ?, ?, ?);",
                    [run_id, command, node_id, status, exec_time, started_at, msg],
                )
        else:
            con.execute(
                "INSERT INTO meta.pipeline_runs VALUES (?, ?, ?, ?, ?, ?, ?);",
                [
                    run_id,
                    command,
                    "batch_summary",
                    "success" if success else "error",
                    duration_sec,
                    started_at,
                    error_message,
                ],
            )
    finally:
        con.close()


def run_dbt_pipeline(cli_args: list[str] | None = None) -> int:
    """Ejecuta comandos dbt con control de excepciones y auditoría de tiempos."""
    args = cli_args or ["build"]
    command_str = " ".join(args)
    run_id = str(uuid.uuid4())
    started_at = datetime.now(UTC).replace(tzinfo=None)
    t0 = time.perf_counter()

    logger.info("Iniciando lote dbt [%s] -> Comando: dbt %s", run_id[:8], command_str)

    try:
        dbt = dbtRunner()
        res: dbtRunnerResult = dbt.invoke(args)
        elapsed = round(time.perf_counter() - t0, 4)

        node_results: list[Any] = []
        if isinstance(res.result, RunExecutionResult):
            node_results = list(res.result.results)

        error_msg = str(res.exception) if res.exception else None
        _persist_audit_log(
            run_id=run_id,
            command=command_str,
            started_at=started_at,
            duration_sec=elapsed,
            success=res.success,
            node_results=node_results,
            error_message=error_msg,
        )

        if not res.success:
            logger.error(
                "Lote dbt [%s] falló tras %.3fs. Detalle registrado en meta.pipeline_runs.",
                run_id[:8],
                elapsed,
            )
            return 1

        logger.info(
            "Lote dbt [%s] completado exitosamente en %.3fs (%d nodos procesados).",
            run_id[:8],
            elapsed,
            len(node_results),
        )
        return 0

    except Exception as exc:
        elapsed = round(time.perf_counter() - t0, 4)
        logger.exception("Fallo crítico no controlado en pipeline dbt")
        _persist_audit_log(
            run_id=run_id,
            command=command_str,
            started_at=started_at,
            duration_sec=elapsed,
            success=False,
            node_results=[],
            error_message=str(exc),
        )
        return 1


if __name__ == "__main__":
    sys.exit(run_dbt_pipeline(sys.argv[1:]))
