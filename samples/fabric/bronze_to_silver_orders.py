# Fabric notebook — Bronze → Silver conformed orders
# Illustrative PySpark for Microsoft Fabric Lakehouse (enterprise client retail domain)

from pyspark.sql import functions as F
from pyspark.sql.types import StructType, StructField, StringType, DecimalType, TimestampType

BRONZE_PATH = "Tables/bronze_orders"
SILVER_PATH = "Tables/silver_orders"

schema = StructType([
    StructField("order_id", StringType(), False),
    StructField("customer_ref", StringType(), True),
    StructField("currency", StringType(), True),
    StructField("amount", DecimalType(18, 2), True),
    StructField("source_system", StringType(), True),
    StructField("ingested_at", TimestampType(), True),
])

bronze = spark.read.format("delta").load(BRONZE_PATH)

silver = (
    bronze
    .filter(F.col("order_id").isNotNull())
    .withColumn("amount", F.col("amount").cast("decimal(18,2)"))
    .withColumn("currency", F.upper(F.trim("currency")))
    .withColumn("record_hash", F.sha2(F.concat_ws("|", "order_id", "amount", "currency"), 256))
    .withColumn("processed_at", F.current_timestamp())
    .dropDuplicates(["order_id", "source_system"])
)

(
    silver.write
    .format("delta")
    .mode("append")
    .option("mergeSchema", "true")
    .save(SILVER_PATH)
)

print(f"Silver rows written: {silver.count()}")
