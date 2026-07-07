"""
Step 7b — Data quality (Python): post-PySpark validation before promoting to gold.
Typical runtime: Fabric notebook cell, ADF Azure Function, or Synapse notebook.
"""
from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timedelta, timezone

from pyspark.sql import DataFrame, functions as F


@dataclass
class DqResult:
    check_name: str
    passed: bool
    detail: str


def check_row_count_positive(df: DataFrame, name: str = "row_count_positive") -> DqResult:
    count = df.count()
    return DqResult(name, count > 0, f"rows={count}")


def check_max_latency_hours(df: DataFrame, ts_col: str, max_hours: int = 24) -> DqResult:
    latest = df.agg(F.max(ts_col).alias("mx")).collect()[0]["mx"]
    if latest is None:
        return DqResult("freshness", False, "no timestamps")
    age = datetime.now(timezone.utc) - latest.replace(tzinfo=timezone.utc)
    ok = age <= timedelta(hours=max_hours)
    return DqResult("freshness", ok, f"age_hours={age.total_seconds() / 3600:.2f}")


def check_duplicate_keys(df: DataFrame, keys: list[str]) -> DqResult:
    dupes = (
        df.groupBy(*keys)
        .count()
        .filter(F.col("count") > 1)
        .count()
    )
    return DqResult("unique_keys", dupes == 0, f"duplicate_groups={dupes}")


def run_dq_gate(silver_orders: DataFrame) -> list[DqResult]:
    results = [
        check_row_count_positive(silver_orders),
        check_max_latency_hours(silver_orders, "processed_at", max_hours=24),
        check_duplicate_keys(silver_orders, ["order_id", "source_system"]),
    ]
    failures = [r for r in results if not r.passed]
    if failures:
        msgs = "; ".join(f"{r.check_name}: {r.detail}" for r in failures)
        raise ValueError(f"DQ gate failed — {msgs}")
    return results


# --- Fabric / Synapse entrypoint ---
# silver_df = spark.table("silver_orders")
# print(run_dq_gate(silver_df))
