# Step 4 — Transform: SCD Type 2 dimension (customer) — industry standard PySpark + Delta MERGE
# Runtime: Fabric / Synapse Spark

from pyspark.sql import DataFrame, functions as F

STAGING_TABLE = "stg_customer_cdc"
DIM_TABLE = "dim_customer_scd2"


def build_scd2_changes(staging: DataFrame, dim: DataFrame) -> DataFrame:
  """Detect new/changed customers vs current active row (is_current = 1)."""
  active = dim.filter(F.col("is_current") == 1)

  joined = staging.alias("s").join(
    active.alias("d"),
    F.col("s.external_ref") == F.col("d.external_ref"),
    "full_outer",
  )

  return (
    joined
    .withColumn(
      "change_type",
      F.when(F.col("d.customer_sk").isNull(), F.lit("INSERT"))
      .when(
        F.sha2(
          F.concat_ws("|", F.col("s.email"), F.col("s.full_name"), F.col("s.country_code")),
          256,
        )
        != F.col("d.record_hash"),
        F.lit("UPDATE"),
      )
      .otherwise(F.lit("NO_CHANGE")),
    )
    .select(
      "s.external_ref",
      "s.email",
      "s.full_name",
      "s.country_code",
      "d.customer_sk",
      "change_type",
    )
  )


def apply_scd2_merge(changes: DataFrame) -> None:
  from delta.tables import DeltaTable

  to_insert = changes.filter(F.col("change_type") == F.lit("INSERT"))
  to_update = changes.filter(F.col("change_type") == F.lit("UPDATE"))

  if spark.catalog.tableExists(DIM_TABLE) is False:
    (
      to_insert
      .withColumn("customer_sk", F.monotonically_increasing_id())
      .withColumn("valid_from", F.current_timestamp())
      .withColumn("valid_to", F.lit(None).cast("timestamp"))
      .withColumn("is_current", F.lit(1))
      .withColumn(
        "record_hash",
        F.sha2(F.concat_ws("|", "email", "full_name", "country_code"), 256),
      )
      .write.format("delta").mode("overwrite").saveAsTable(DIM_TABLE)
    )
    return

  dim = DeltaTable.forName(spark, DIM_TABLE)

  # Expire old versions
  expire_keys = to_update.select("customer_sk").distinct()
  if expire_keys.count() > 0:
    (
      dim.alias("d")
      .merge(expire_keys.alias("u"), "d.customer_sk = u.customer_sk")
      .whenMatchedUpdate(
        condition="d.is_current = 1",
        set={
          "valid_to": F.current_timestamp(),
          "is_current": F.lit(0),
        },
      )
      .execute()
    )

  # Insert new current rows (INSERT + UPDATE new versions)
  new_rows = (
    changes.filter(F.col("change_type").isin("INSERT", "UPDATE"))
    .withColumn("customer_sk", F.monotonically_increasing_id())
    .withColumn("valid_from", F.current_timestamp())
    .withColumn("valid_to", F.lit(None).cast("timestamp"))
    .withColumn("is_current", F.lit(1))
    .withColumn(
      "record_hash",
      F.sha2(F.concat_ws("|", "email", "full_name", "country_code"), 256),
    )
  )
  new_rows.write.format("delta").mode("append").saveAsTable(DIM_TABLE)


staging_df = spark.table(STAGING_TABLE)
dim_df = spark.table(DIM_TABLE) if spark.catalog.tableExists(DIM_TABLE) else spark.createDataFrame([], staging_df.schema)
changes_df = build_scd2_changes(staging_df, dim_df)
apply_scd2_merge(changes_df)
