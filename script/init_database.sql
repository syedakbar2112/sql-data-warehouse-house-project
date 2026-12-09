/+
  =========================
  Create Database and schemas
  =========================
  Script Purpose:
  This script creates a new database named Dtawarehouse after checking if it already exists if the database exists it dropped and create.
  additionally, the script setup three schemas withinthe database bronze, silver and gold.
  
  WARNING:
  Rnning this script will drop the entire 'datawarehouse' database if exists.
  All data in the database will be permanently deleted proceed with caution
  and ensure you have proper backup before running the scriot.
  +/



-- create Database 'datawarehouse'
USE master;
GO
  -- Drop and recreate the 'Dataarehouse'database
  IF EXISTS (SELECT 1 FROM sys.database where name = datawarehouse')
  BEGIN
    ALTER DATABASE Datawarehouse SET SINGLE_USER ROLLBACK IMMEDIATE;
    DROP DATABASE Datawarehouse;
  END;
  GO
  
--CREATE DATABASE 'Datawarehouse' database
  CREATE DATABASE Datawarehouse;
  GO
  
USE Datawarehouse;
  GO

  --Create schemas
  
CREATE SCHEMA bronze;
GO
CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;
GO
