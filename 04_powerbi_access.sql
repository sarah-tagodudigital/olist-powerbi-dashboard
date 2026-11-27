-- =====================================================================
-- Power BI access: dedicated service user + read-only role
-- (principle of least privilege; authentication by RSA key pair)
-- Replace <YOUR_RSA_PUBLIC_KEY> with your own public key.
-- NEVER commit a private key.
-- =====================================================================

CREATE ROLE IF NOT EXISTS POWERBI_ROLE;

GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE POWERBI_ROLE;
GRANT USAGE ON DATABASE OLIST TO ROLE POWERBI_ROLE;
GRANT USAGE ON SCHEMA OLIST.GOLD TO ROLE POWERBI_ROLE;
GRANT SELECT ON ALL TABLES IN SCHEMA OLIST.GOLD TO ROLE POWERBI_ROLE;
GRANT SELECT ON FUTURE TABLES IN SCHEMA OLIST.GOLD TO ROLE POWERBI_ROLE;

CREATE USER IF NOT EXISTS POWERBI_USER
    TYPE = SERVICE
    DEFAULT_ROLE = POWERBI_ROLE
    DEFAULT_WAREHOUSE = COMPUTE_WH
    RSA_PUBLIC_KEY = '<YOUR_RSA_PUBLIC_KEY>';

GRANT ROLE POWERBI_ROLE TO USER POWERBI_USER;
