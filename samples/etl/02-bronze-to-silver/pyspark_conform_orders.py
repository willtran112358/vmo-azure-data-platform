# Step 3 — Transform: Bronze → Silver (conformed orders)
# Runtime: Microsoft Fabric Spark notebook / Synapse Spark pool
# Pattern: read Delta/Parquet bronze, apply typing, dedupe, hash, merge into silver

from pyspark.sql import DataFrame, functions as F
from pyspark.sql.types import DecimalType

BRONZE_TABLE = "bronze_orders"
SILVER_TABLE = "silver_orders"


def conform_orders(bronze: DataFrame) -> DataFrame:
  return (
    bronze
    .filter(F.col("order_id").isNotNull())
    .withColumn("order_id", F.trim("order_id"))
    .withColumn("currency", F.upper(F.trim("currency")))
    .withColumn("amount", F.col("amount").cast(DecimalType(18, 2)))
    .withColumn("order_ts", F.to_timestamp("order_ts"))
    .withColumn("source_system", F.coalesce("source_system", F.lit("unknown")))
    .withColumn(
      "record_hash",
      F.sha2(F.concat_ws("|", "order_id", "amount", "currency", "status"), 256),
    )
    .withColumn("processed_at", F.current_timestamp())
    .dropDuplicates(["order_id", "source_system"])
  )


def merge_silver(conformed: DataFrame) -> None:
  from delta.tables import DeltaTable

  if not spark.catalog.tableExists(SILVER_TABLE):
    conformed.write.format("delta").mode("overwrite").saveAsTable(SILVER_TABLE)
    return

  target = DeltaTable.forName(spark, SILVER_TABLE)
  (
    target.alias("t")
    .merge(
      conformed.alias("s"),
      "t.order_id = s.order_id AND t.source_system = s.source_system",
    )
    .whenMatchedUpdate(
      condition="t.record_hash <> s.record_hash",
      set={
        "amount": "s.amount",
        "currency": "s.currency",
        "status": "s.status",
        "record_hash": "s.record_hash",
        "processed_at": "s.processed_at",
      },
    )
    .whenNotMatchedInsertAll()
    .execute()
  )


bronze_df = spark.table(BRONZE_TABLE)
silver_df = conform_orders(bronze_df)
merge_silver(silver_df)
print(f"Silver rows: {spark.table(SILVER_TABLE).count()}")
