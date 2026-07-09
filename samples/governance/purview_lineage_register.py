"""
Purview lineage registration stub — register ADF pipeline → Fabric table lineage.
Illustrative; wire to Purview REST API in production.
"""
from dataclasses import dataclass
from typing import List


@dataclass
class LineageEdge:
    source_qualified_name: str
    target_qualified_name: str
    process_name: str
    process_type: str  # ADF | LogicApp | FabricNotebook


def build_lineage_for_order_pipeline() -> List[LineageEdge]:
    return [
        LineageEdge(
            "azure://stdtxdp/sftp/partner/orders",
            "azure://stdtxdp/bronze/orders",
            "pl_bronze_ingest_client_files",
            "ADF",
        ),
        LineageEdge(
            "azure://stdtxdp/bronze/orders",
            "fabric://lakehouse/silver_orders",
            "nb_bronze_to_silver_orders",
            "FabricNotebook",
        ),
        LineageEdge(
            "fabric://lakehouse/silver_orders",
            "fabric://warehouse/gold_sales_daily",
            "pl_gold_sales_mart",
            "FabricDataPipeline",
        ),
    ]


if __name__ == "__main__":
    for edge in build_lineage_for_order_pipeline():
        print(f"{edge.process_type}: {edge.source_qualified_name} -> {edge.target_qualified_name}")
