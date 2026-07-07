"""
Build a vector index from curated corpus chunks.
Runtime: Azure Function, container job, or Azure ML command job.
"""
from __future__ import annotations

import os
from typing import Iterable

from openai import AzureOpenAI


def iter_chunks() -> Iterable[dict]:
    # Replace with Fabric SQL, Warehouse export, or parquet reader in production.
    yield {
        "chunk_id": "doc_1_1",
        "document_id": "doc_1",
        "title": "Order return policy",
        "chunk": "Customers can return items within 30 days with proof of purchase.",
        "domain": "commerce",
        "source_uri": "https://kb.example.com/returns",
    }


def create_embedding(client: AzureOpenAI, text: str) -> list[float]:
    response = client.embeddings.create(
        model=os.environ["AZURE_OPENAI_EMBEDDING_DEPLOYMENT"],
        input=text,
    )
    return response.data[0].embedding


def upsert_vector_document(doc: dict, vector: list[float]) -> None:
    # Replace with Azure AI Search SDK upsert in production.
    payload = {
        "id": doc["chunk_id"],
        "document_id": doc["document_id"],
        "title": doc["title"],
        "content": doc["chunk"],
        "domain": doc["domain"],
        "source_uri": doc["source_uri"],
        "content_vector": vector,
    }
    print(f"UPSERT {payload['id']} len(vector)={len(vector)}")


def run() -> None:
    client = AzureOpenAI(
        api_version="2024-02-01",
        azure_endpoint=os.environ["AZURE_OPENAI_ENDPOINT"],
        api_key=os.environ["AZURE_OPENAI_API_KEY"],
    )

    for doc in iter_chunks():
        vector = create_embedding(client, doc["chunk"])
        upsert_vector_document(doc, vector)


if __name__ == "__main__":
    run()
