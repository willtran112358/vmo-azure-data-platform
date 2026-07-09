"""
ADF custom activity / Fabric notebook helper — batch load DataFrame to Snowflake.
Uses key-pair or password auth from Key Vault in production.
"""
from __future__ import annotations

import os
from typing import Any

import snowflake.connector


def get_connection() -> snowflake.connector.SnowflakeConnection:
    return snowflake.connector.connect(
        account=os.environ["SNOWFLAKE_ACCOUNT"],
        user=os.environ["SNOWFLAKE_USER"],
        password=os.environ["SNOWFLAKE_PASSWORD"],
        warehouse=os.environ.get("SNOWFLAKE_WAREHOUSE", "WH_LOAD"),
        database=os.environ.get("SNOWFLAKE_DATABASE", "VMO_DP"),
        schema=os.environ.get("SNOWFLAKE_SCHEMA", "BRONZE"),
        role=os.environ.get("SNOWFLAKE_ROLE", "LOADER"),
    )


def write_rows(table: str, rows: list[dict[str, Any]]) -> int:
    if not rows:
        return 0

    columns = list(rows[0].keys())
    placeholders = ", ".join(["%s"] * len(columns))
    col_list = ", ".join(columns)
    sql = f"INSERT INTO {table} ({col_list}) VALUES ({placeholders})"

    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.executemany(sql, [tuple(r[c] for c in columns) for r in rows])

    return len(rows)


if __name__ == "__main__":
    sample = [
        {
            "order_id": "ORD-1001",
            "customer_ref": "C-001",
            "currency": "USD",
            "amount": 120.50,
            "status": "confirmed",
            "source_system": "crm",
        }
    ]
    print(f"Loaded {write_rows('orders_raw', sample)} rows")
