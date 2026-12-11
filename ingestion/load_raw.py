from pathlib import Path
import duckdb


def load_raw_data(con, file_path: Path, table_name: str):

    if not file_path.exists():
        raise FileNotFoundError(f"File not found: {file_path}")
    if not file_path.is_file():
        raise ValueError(f"Path is not a file: {file_path}")

    con.execute("CREATE SCHEMA IF NOT EXISTS raw")

    con.execute(
        f"""
    CREATE OR REPLACE TABLE raw.{table_name} AS
    SELECT * FROM read_csv(?,all_varchar=True)
    """,
        [str(file_path)],
    )

    print(
        f"Loaded {table_name} into raw schema." "数据库行数",
        con.sql(f"SELECT count(*) as num_rows FROM raw.{table_name}").fetchall(),
    )


if __name__ == "__main__":

    project_root = Path(__file__).resolve().parents[1]
    data_dir = project_root / "data" / "raw" / "ecommerce"

    target_dir = project_root / "data" / "warehouse"
    target_dir.mkdir(parents=True, exist_ok=True)

    raw_data = {
        "customers": data_dir / "olist_customers_dataset.csv",
        "orders": data_dir / "olist_orders_dataset.csv",
        "order_items": data_dir / "olist_order_items_dataset.csv",
        "order_payments": data_dir / "olist_order_payments_dataset.csv",
    }

    with duckdb.connect(target_dir / "ecommerce.duckdb") as con:
        con.execute("BEGIN TRANSACTION")
        try:
            for table_name, file_path in raw_data.items():
                load_raw_data(con, file_path, table_name)
        except Exception:
            con.execute("ROLLBACK")
            raise
        else:
            con.execute("COMMIT")
