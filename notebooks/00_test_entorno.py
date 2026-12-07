import marimo

__generated_with = "0.25.2"
app = marimo.App(width="medium")


@app.cell
def _():
    import sys
    from pathlib import Path
    import duckdb
    import marimo as mo

    ROOT = Path(__file__).resolve().parents[1]
    db_path = ROOT / "data_warehouse.duckdb"
    csv_crm = ROOT / "datasets" / "source_crm" / "cust_info.csv"

    mo.md(
        f"""
        ### Verificación de entorno `dwh_1st_project`
        - **Python activo:** `{sys.executable}`
        - **DuckDB versión:** `{duckdb.__version__}`
        - **Base de datos en raíz (`data_warehouse.duckdb`):** `{"Encontrada" if db_path.exists() else "No encontrada"}`
        - **Dataset CRM (`cust_info.csv`):** `{"Encontrado" if csv_crm.exists() else "No encontrado"}`
        """
    )
    return csv_crm, db_path, duckdb, mo


@app.cell
def _(db_path, duckdb, mo):
    con = duckdb.connect(str(db_path), read_only=True)
    tablas_dwh = con.sql("SHOW ALL TABLES").pl()
    con.close()

    mo.vstack([
        mo.md("#### Tablas actuales dentro de `data_warehouse.duckdb`"),
        tablas_dwh if not tablas_dwh.is_empty() else mo.callout("La base de datos está conectada, pero aún no tiene tablas creadas.", kind="info")
    ])
    return


@app.cell
def _(mo):
    limite_filas = mo.ui.slider(start=5, stop=50, step=5, value=10, label="Filas a previsualizar:")
    limite_filas
    return (limite_filas,)


@app.cell
def _(csv_crm, limite_filas, mo):
    # Celda SQL nativa de marimo ejecutada con DuckDB en memoria sobre el CSV
    muestra_crm = mo.sql(
        f"""
        SELECT *
        FROM read_csv('{csv_crm.as_posix()}')
        LIMIT {limite_filas.value}
        """
    )
    return


if __name__ == "__main__":
    app.run()
