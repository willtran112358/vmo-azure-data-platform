-- Snowflake ↔ Azure ADLS Gen2 — storage integration and external stage
-- Prerequisite: Azure service principal + SAS delegated to Snowflake tenant

USE ROLE ACCOUNTADMIN;
USE DATABASE VMO_DP;
USE SCHEMA BRONZE;

-- 1) Storage integration (run once per environment)
CREATE OR REPLACE STORAGE INTEGRATION adls_vmo_integration
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'AZURE'
  ENABLED = TRUE
  AZURE_TENANT_ID = '<azure-tenant-id>'
  STORAGE_ALLOWED_LOCATIONS = (
    'azure://stvmodpdev.blob.core.windows.net/bronze/',
    'azure://stvmodpdev.blob.core.windows.net/silver/'
  );

-- DESC INTEGRATION adls_vmo_integration;  -- copy AZURE_CONSENT_URL for SP setup in Azure

-- 2) External stage on ADLS bronze orders path
CREATE OR REPLACE STAGE stg_adls_bronze_orders
  STORAGE_INTEGRATION = adls_vmo_integration
  URL = 'azure://stvmodpdev.blob.core.windows.net/bronze/orders/'
  FILE_FORMAT = (TYPE = PARQUET);

-- 3) File format for JSON API drops (optional)
CREATE OR REPLACE FILE FORMAT ff_json_orders
  TYPE = JSON
  STRIP_OUTER_ARRAY = TRUE;
