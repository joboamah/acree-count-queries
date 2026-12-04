-- Table 7: inventory of the ACREE production database in the extract.
-- Run against the restored extract: ./query.sh sql/table7.sql   (see load_extract.sh)
-- Items that cannot come from the restored tables (number of DB1 tables, telemetry rows, database size, stored
-- files) are in live_and_files.sh.
-- Times: installDate / removalDate in DB2.FieldSensor are epoch milliseconds (UTC).

-- T7.1 User records by role (Users.userType: F farmer, P research team (PHREC), A administrator, G guest)
SELECT 'T7.1 user records' AS item, COUNT(*) AS total,
       SUM(userType = 'F') AS farmer, SUM(userType = 'P') AS research_team,
       SUM(userType = 'A') AS administrator, SUM(userType = 'G') AS guest
  FROM DB2.Users;

-- T7.2 Farms, T7.3 Fields
SELECT 'T7.2 farms' AS item, COUNT(*) AS n FROM DB2.Farms
UNION ALL
SELECT 'T7.3 fields', COUNT(*) FROM DB2.FarmFields;

-- T7.4 User-farm memberships: links between a user record and a farm, from three sources, as the next version merged them:
--   assigned users (userFarm), farm owners (Farms.farmerId) and affiliates (Users.affiliatedTo = a farm id).
USE DB2;
DROP TEMPORARY TABLE IF EXISTS m;
CREATE TEMPORARY TABLE m AS
  SELECT userId AS user_id, farmId AS farm_id FROM DB2.userFarm
  UNION
  SELECT farmerId, id FROM DB2.Farms WHERE farmerId IS NOT NULL
  UNION
  SELECT u.id, u.affiliatedTo FROM DB2.Users u JOIN DB2.Farms f ON f.id = u.affiliatedTo;
SELECT 'T7.4 user-farm memberships' AS item,
       COUNT(*) AS memberships,
       COUNT(DISTINCT user_id) AS user_records_with_one,
       COUNT(DISTINCT CASE WHEN u.userType <> 'A' THEN user_id END) AS not_administrators,
       (SELECT COUNT(*) FROM DB2.Users) - COUNT(DISTINCT user_id) AS user_records_with_none,
       (SELECT COUNT(*) FROM DB2.userFarm) AS from_userFarm_rows
  FROM m JOIN DB2.Users u ON u.id = m.user_id;

-- T7.5 Devices: sensor units, cameras and stations in the installation records, identified by sensor type and
-- device code (MariaDB comparison: case-insensitive, trailing spaces ignored, as the production database itself compares).
SELECT 'T7.5 devices' AS item,
       COUNT(DISTINCT sensorTypeCode, deviceCode) AS by_type_and_code,
       COUNT(DISTINCT deviceCode) AS by_code_only
  FROM DB2.FieldSensor;

-- T7.6 Installation records, and exact duplicates (every column equal except the row id)
SELECT 'T7.6 installation records' AS item, COUNT(*) AS records,
       (SELECT COALESCE(SUM(n - 1), 0) FROM (
          SELECT COUNT(*) n FROM DB2.FieldSensor
           GROUP BY fieldId, sensorTypeCode, deviceCode, title, lat, lng, removalDate, installDate, numberOfSensors,
                    legends, striplines, avgNumOfSensors, isChart, extras, avgParams, availableWaterInputs, timezone,
                    createdAt, sensorConfig
          HAVING COUNT(*) > 1) d) AS exact_duplicates
  FROM DB2.FieldSensor;

-- T7.7 Active installations: installed at or before time T and not removed before it (no removal date = active).
--   at the extract time, 2026-11-07 05:24 UTC (when DB2.FieldSensor was extracted)
SET @t_extract = UNIX_TIMESTAMP(CONVERT_TZ('2026-11-07 05:24:00', '+00:00', @@session.time_zone)) * 1000;
--   on July 7, 2026 (any part of the day, UTC)
SET @jul7_start = UNIX_TIMESTAMP(CONVERT_TZ('2026-07-07 00:00:00', '+00:00', @@session.time_zone)) * 1000;
SET @jul7_end   = UNIX_TIMESTAMP(CONVERT_TZ('2026-07-08 00:00:00', '+00:00', @@session.time_zone)) * 1000;
SELECT 'T7.7 active at extract time' AS item, COUNT(*) AS installations, COUNT(DISTINCT fieldId) AS fields,
       COUNT(DISTINCT sensorTypeCode, deviceCode) AS devices
  FROM DB2.FieldSensor
 WHERE installDate <= @t_extract AND (removalDate IS NULL OR removalDate > @t_extract)
UNION ALL
SELECT 'T7.7 active on 2026-07-07', COUNT(*), COUNT(DISTINCT fieldId), COUNT(DISTINCT sensorTypeCode, deviceCode)
  FROM DB2.FieldSensor
 WHERE installDate < @jul7_end AND (removalDate IS NULL OR removalDate >= @jul7_start);
