"""
Step 1 — Extract: pull REST API pages and land raw JSON to ADLS Bronze.
Typical runtime: Azure Functions (timer), Fabric notebook, or ADF Custom activity.

Uses managed identity (DefaultAzureCredential) — no secrets in code.
"""
from __future__ import annotations

import json
import os
from datetime import datetime, timezone
from typing import Any, Iterator
from urllib.parse import urlencode

import requests
from azure.identity import DefaultAzureCredential
from azure.storage.filedatalake import DataLakeServiceClient

STORAGE_ACCOUNT = os.environ["ADLS_ACCOUNT_NAME"]
FILESYSTEM = "bronze"
API_BASE = os.environ.get("ORDERS_API_URL", "https://api.client.example.com/v1/orders")
PAGE_SIZE = 500


def fetch_orders(updated_since: str, token: str) -> Iterator[list[dict[str, Any]]]:
    """Page through cursor-based REST API (common SaaS pattern)."""
    cursor: str | None = None
    headers = {"Authorization": f"Bearer {token}", "Accept": "application/json"}

    while True:
        params: dict[str, str | int] = {"limit": PAGE_SIZE, "updated_since": updated_since}
        if cursor:
            params["cursor"] = cursor
        url = f"{API_BASE}?{urlencode(params)}"
        resp = requests.get(url, headers=headers, timeout=60)
        resp.raise_for_status()
        body = resp.json()
        yield body.get("items", [])
        cursor = body.get("next_cursor")
        if not cursor:
            break


def write_bronze_batch(records: list[dict[str, Any]], run_id: str) -> str:
    """Append-only bronze path: bronze/orders/ingest_date=YYYY-MM-DD/run_id=.../part.json"""
    now = datetime.now(timezone.utc)
    ingest_date = now.strftime("%Y-%m-%d")
    path = (
        f"orders/ingest_date={ingest_date}/run_id={run_id}/"
        f"part_{now.strftime('%H%M%S')}.json"
    )

    credential = DefaultAzureCredential()
    service = DataLakeServiceClient(
        account_url=f"https://{STORAGE_ACCOUNT}.dfs.core.windows.net",
        credential=credential,
    )
    fs = service.get_file_system_client(FILESYSTEM)
    file_client = fs.get_file_client(path)
    payload = json.dumps(records, default=str).encode("utf-8")
    file_client.upload_data(payload, overwrite=True, length=len(payload))
    return path


def run(updated_since: str, access_token: str) -> dict[str, Any]:
    run_id = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    total = 0
    paths: list[str] = []

    for batch in fetch_orders(updated_since, access_token):
        if not batch:
            continue
        paths.append(write_bronze_batch(batch, run_id))
        total += len(batch)

    return {"run_id": run_id, "rows": total, "paths": paths}


if __name__ == "__main__":
    # Token from Key Vault / managed identity exchange in production
    token = os.environ["ORDERS_API_TOKEN"]
    watermark = os.environ.get("WATERMARK", "2026-01-01T00:00:00Z")
    print(json.dumps(run(watermark, token), indent=2))
