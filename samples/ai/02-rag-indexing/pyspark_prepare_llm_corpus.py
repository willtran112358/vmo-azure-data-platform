# Prepare governed documents for RAG: normalize text, chunk content, attach metadata.
# Runtime: Microsoft Fabric / Synapse Spark

from pyspark.sql import Window, functions as F

SOURCE_TABLE = "gold_knowledge_documents"
TARGET_TABLE = "gold_llm_corpus_chunks"
CHUNK_SIZE = 1200


def chunk_text(text: str, chunk_size: int = CHUNK_SIZE) -> list[str]:
    if text is None:
        return []
    text = " ".join(text.split())
    return [text[i:i + chunk_size] for i in range(0, len(text), chunk_size)]


chunk_text_udf = F.udf(chunk_text, "array<string>")

docs = (
    spark.table(SOURCE_TABLE)
    .filter(F.col("is_deleted") == 0)
    .filter(F.col("security_classification").isin("public", "internal"))
    .select("document_id", "title", "body_text", "domain", "source_uri", "updated_at")
)

chunks = (
    docs
    .withColumn("chunk_list", chunk_text_udf("body_text"))
    .withColumn("chunk", F.explode("chunk_list"))
    .withColumn("chunk_ordinal", F.row_number().over(Window.partitionBy("document_id").orderBy(F.monotonically_increasing_id())))
    .withColumn("chunk_id", F.concat_ws("_", "document_id", F.col("chunk_ordinal")))
    .drop("chunk_list")
)

(
    chunks.write
    .format("delta")
    .mode("overwrite")
    .option("overwriteSchema", "true")
    .saveAsTable(TARGET_TABLE)
)

print(f"Prepared chunks: {spark.table(TARGET_TABLE).count()}")
