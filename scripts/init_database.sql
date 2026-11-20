/*
=============================================================
Create Schemas in DuckDB Data Warehouse
=============================================================
Script Purpose:
    This script initializes the three Medallion Architecture schemas
    ('bronze', 'silver', and 'gold') inside the DuckDB database file.
    If the schemas already exist, they are dropped with CASCADE and recreated.

WARNING:
    Running this script will permanently delete all tables, views, and data
    stored inside the 'bronze', 'silver', and 'gold' schemas.
*/

-- Drop existing schemas cleanly if re-initializing
DROP SCHEMA IF EXISTS gold CASCADE;
DROP SCHEMA IF EXISTS silver CASCADE;
DROP SCHEMA IF EXISTS bronze CASCADE;

-- Create Medallion Architecture schemas
CREATE SCHEMA bronze;
CREATE SCHEMA silver;
CREATE SCHEMA gold;