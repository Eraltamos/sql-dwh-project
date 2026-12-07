import marimo

__generated_with = "0.26.0"
app = marimo.App(width="medium")


@app.cell
def _():
    from pathlib import Path

    import duckdb
    import marimo as mo

    root_dir = Path(__file__).resolve().parents[1]
    db_path = root_dir / "data_warehouse.duckdb"
    return db_path, duckdb, mo


@app.cell
def _(db_path, duckdb, mo):
    with duckdb.connect(str(db_path), read_only=True) as con:
        rows = con.sql(
            "SELECT DISTINCT category FROM gold.dim_products WHERE category IS NOT NULL ORDER BY category"
        ).fetchall()

    categorias = ["Todas"] + [str(r[0]) for r in rows]
    selector_categoria = mo.ui.dropdown(
        options=categorias,
        value="Todas",
        label="Filtrar categoría de producto:",
    )
    mo.vstack(
        [
            mo.md("## Tablero Ejecutivo — Capa Gold (`dwh_1st_project`)"),
            selector_categoria,
        ]
    )
    return (selector_categoria,)


@app.cell
def _(db_path, duckdb, mo, selector_categoria):
    categoria = selector_categoria.value
    with duckdb.connect(str(db_path), read_only=True) as con:
        if categoria == "Todas":
            kpi_row = con.sql(
                """
                SELECT
                    COALESCE(SUM(sales_amount), 0) AS ingresos,
                    COUNT(DISTINCT order_number) AS ordenes,
                    COUNT(DISTINCT customer_key) AS clientes_activos,
                    COALESCE(SUM(quantity), 0) AS unidades
                FROM gold.fact_sales
                """
            ).fetchone()
        else:
            kpi_row = con.sql(
                """
                SELECT
                    COALESCE(SUM(f.sales_amount), 0) AS ingresos,
                    COUNT(DISTINCT f.order_number) AS ordenes,
                    COUNT(DISTINCT f.customer_key) AS clientes_activos,
                    COALESCE(SUM(f.quantity), 0) AS unidades
                FROM gold.fact_sales f
                JOIN gold.dim_products p ON f.product_key = p.product_key
                WHERE p.category = ?
                """,
                [categoria],
            ).fetchone()

    ingresos, ordenes, clientes, unidades = (
        kpi_row if kpi_row is not None else (0, 0, 0, 0)
    )
    mo.hstack(
        [
            mo.stat(label="Ingresos Totales", value=f"${ingresos:,.0f}", bordered=True),
            mo.stat(label="Órdenes Únicas", value=f"{ordenes:,}", bordered=True),
            mo.stat(label="Clientes con Compras", value=f"{clientes:,}", bordered=True),
            mo.stat(label="Unidades Vendidas", value=f"{unidades:,}", bordered=True),
        ],
        widths="equal",
    )
    return


@app.cell
def _(db_path, duckdb, mo, selector_categoria):
    categoria = selector_categoria.value
    with duckdb.connect(str(db_path), read_only=True) as con:
        if categoria == "Todas":
            detalle_subcat = con.sql(
                """
                SELECT
                    COALESCE(p.category, 'Sin categoría') AS categoria,
                    COALESCE(p.subcategory, 'Sin subcategoría') AS subcategoria,
                    COUNT(DISTINCT f.order_number) AS ordenes,
                    SUM(f.quantity) AS unidades,
                    SUM(f.sales_amount) AS ventas_totales,
                    ROUND(AVG(f.price), 2) AS precio_promedio
                FROM gold.fact_sales f
                JOIN gold.dim_products p ON f.product_key = p.product_key
                GROUP BY 1, 2
                ORDER BY ventas_totales DESC
                """
            ).pl()
        else:
            detalle_subcat = con.sql(
                """
                SELECT
                    COALESCE(p.category, 'Sin categoría') AS categoria,
                    COALESCE(p.subcategory, 'Sin subcategoría') AS subcategoria,
                    COUNT(DISTINCT f.order_number) AS ordenes,
                    SUM(f.quantity) AS unidades,
                    SUM(f.sales_amount) AS ventas_totales,
                    ROUND(AVG(f.price), 2) AS precio_promedio
                FROM gold.fact_sales f
                JOIN gold.dim_products p ON f.product_key = p.product_key
                WHERE p.category = ?
                GROUP BY 1, 2
                ORDER BY ventas_totales DESC
                """,
                [categoria],
            ).pl()

    mo.vstack(
        [
            mo.md("### Desglose de Ventas por Subcategoría"),
            detalle_subcat,
        ]
    )
    return


@app.cell
def _(db_path, duckdb, mo):
    with duckdb.connect(str(db_path), read_only=True) as con:
        auditoria_lotes = con.sql(
            """
            SELECT
                SUBSTRING(run_id, 1, 8) AS lote_id,
                command AS comando,
                MIN(started_at) AS inicio_utc,
                COUNT(*) FILTER (WHERE node_id != 'batch_summary') AS nodos_ejecutados,
                COUNT(*) FILTER (WHERE status IN ('success', 'pass')) AS nodos_ok,
                COUNT(*) FILTER (WHERE status IN ('error', 'fail')) AS nodos_fallidos,
                ROUND(MAX(CASE WHEN node_id = 'batch_summary' THEN execution_sec ELSE 0 END), 3) AS duracion_total_s
            FROM meta.pipeline_runs
            GROUP BY run_id, command
            ORDER BY inicio_utc DESC
            LIMIT 10
            """
        ).pl()

    mo.vstack(
        [
            mo.md("### Auditoría Operativa del Pipeline (`meta.pipeline_runs`)"),
            auditoria_lotes,
        ]
    )
    return


if __name__ == "__main__":
    app.run()
