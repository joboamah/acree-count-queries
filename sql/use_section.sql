-- Table 4: inventory of the ACREE production database in the extract.
-- Run against the restored extract: ./query.sh sql/table4.sql   (see load_extract.sh)
-- Items that cannot come from the restored tables (number of DB1 tables, telemetry rows, database size, stored
-- files) are in live_and_files.sh.
-- Times: installDate / removalDate in DB2.FieldSensor are epoch milliseconds (UTC).
USE DB2;
SET time_zone = '+00:00';

-- T4.1 User records by role (Users.userType: F farmer, P research team (PHREC), A administrator, G guest)
SELECT 'T4.1 user records' AS item, COUNT(*) AS total,
       SUM(userType = 'F') AS farmer, SUM(userType = 'P') AS research_team,
       SUM(userType = 'A') AS administrator, SUM(userType = 'G') AS guest
  FROM Users;

-- T4.2 Farms, T4.3 Fields
SELECT 'T4.2 farms' AS item, COUNT(*) AS n FROM Farms
UNION ALL
SELECT 'T4.3 fields', COUNT(*) FROM FarmFields;

-- T4.4 User records linked to a farm, from three sources, as the next version merged them: assigned users
--   (userFarm), farm owners (Farms.farmerId) and affiliates (Users.affiliatedTo = a farm id).
DROP TEMPORARY TABLE IF EXISTS m;
CREATE TEMPORARY TABLE m AS
  SELECT userId AS user_id, farmId AS farm_id FROM userFarm
  UNION
  SELECT farmerId, id FROM Farms WHERE farmerId IS NOT NULL
  UNION
  SELECT u.id, u.affiliatedTo FROM Users u JOIN Farms f ON f.id = u.affiliatedTo;
SELECT 'T4.4 user records linked to a farm' AS item,
       COUNT(DISTINCT user_id) AS user_records,
       COUNT(DISTINCT CASE WHEN u.userType <> 'A' THEN user_id END) AS not_administrators
  FROM m JOIN Users u ON u.id = m.user_id;

-- T4.5 Sensor types and installation records (one record = one device on one field for a dated period)
SELECT COUNT(DISTINCT sensorTypeCode) AS sensor_types, COUNT(*) AS installation_records
  FROM FieldSensor;
