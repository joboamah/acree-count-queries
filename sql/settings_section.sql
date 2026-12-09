-- Section "settings stored as data" (G2): counts and dated examples.
-- Run against the restored extract: ./query.sh sql/settings_section.sql
-- installDate / removalDate are epoch milliseconds (UTC). removalDate is never empty (the application requires one;
-- none of the 546 records is empty or zero). An installation period includes both ends: installDate <= t <= removalDate,
-- so an observation made exactly at the installation or the removal time belongs to the field.
USE DB2;
SET time_zone = '+00:00';

-- S1 Installation records and distinct records (records minus exact duplicates: every column equal except the id).
SELECT 'S1 installations' AS item,
       COUNT(*) AS records,
       COUNT(*) - (SELECT COALESCE(SUM(n - 1), 0) FROM (
          SELECT COUNT(*) n FROM FieldSensor
           GROUP BY fieldId, sensorTypeCode, deviceCode, title, lat, lng, removalDate, installDate, numberOfSensors,
                    legends, striplines, avgNumOfSensors, isChart, extras, avgParams, availableWaterInputs, timezone,
                    createdAt, sensorConfig HAVING COUNT(*) > 1) d) AS distinct_records
  FROM FieldSensor;

-- S3 Records that overlap in time with a record of the same device (sensor type + device code) for another field.
--     Period of a record: from installDate to removalDate, both included.
SELECT 'S3 records overlapping another field' AS item, COUNT(DISTINCT a.id) AS records,
       COUNT(DISTINCT a.sensorTypeCode, a.deviceCode) AS devices
  FROM FieldSensor a
  JOIN FieldSensor b ON b.sensorTypeCode = a.sensorTypeCode AND b.deviceCode = a.deviceCode
                    AND b.fieldId <> a.fieldId AND b.id <> a.id
 WHERE a.installDate <= b.removalDate
   AND b.installDate <= a.removalDate;

-- S4 Pivot GPS trackers (sensorTypeCode 6) linked to more than one field, with their period.
--     The one linked from 2019 to 2025 is oyster_tracker_1: four records, on fields 57, 10, 11 and 58, all
--     2019-04-11 to 2025-05-18 (so the same tracker for four fields at once).
SELECT 'S4 GPS tracker on several fields' AS item, deviceCode, COUNT(DISTINCT fieldId) AS fields, COUNT(*) AS records,
       FROM_UNIXTIME(MIN(installDate) / 1000, '%Y-%m-%d') AS first_install,
       FROM_UNIXTIME(MAX(removalDate) / 1000, '%Y-%m-%d') AS last_removal
  FROM FieldSensor
 WHERE sensorTypeCode = 6
 GROUP BY deviceCode HAVING COUNT(DISTINCT fieldId) > 1;

-- S5 Variable-rate irrigation: zones, and the fields that have them (field configurations)
--     The 7 field configurations are the fields with VRI enabled (FarmFields.hasKZValve = 1), which is what the next
--     version loads as field configurations; the zones themselves are on 5 of those fields.
SELECT 'S5 VRI zones' AS item, COUNT(*) AS zones, COUNT(DISTINCT fieldId) AS fields_with_zones FROM KZMapBoundaries;
SELECT 'S5 VRI-enabled fields (field configurations)' AS item, COUNT(*) AS fields,
       SUM(NULLIF(TRIM(KZGatewayId), '') IS NOT NULL OR NULLIF(TRIM(fieldKZNodeIDs), '') IS NOT NULL) AS with_gateway_or_nodes
  FROM FarmFields WHERE hasKZValve = 1;
SELECT 'S5 zones per field' AS item, fieldId, COUNT(*) AS zones FROM KZMapBoundaries GROUP BY fieldId;

-- S6 Scheduler settings per field: the five values that can be changed (permanentFieldInfo.useDefaults flags)
SELECT 'S6 scheduler profiles' AS item, COUNT(*) AS profiles,
       SUM(useDefaults LIKE '%false%') AS with_a_changed_value
  FROM permanentFieldInfo;

-- S7 Dated example 1: 12 Dragino sensors registered to a new field with installation date 2026-07-09;
--     the registrations logged in the activity log on 2026-08-06.
SELECT 'S7 installations dated 2026-07-09' AS item, fieldId, COUNT(*) AS records,
       GROUP_CONCAT(deviceCode ORDER BY deviceCode) AS devices
  FROM FieldSensor
 WHERE FROM_UNIXTIME(installDate / 1000, '%Y-%m-%d') = '2026-07-09'
 GROUP BY fieldId;
SELECT 'S7 registrations logged on 2026-08-06' AS item, COUNT(*) AS n
  FROM activities
 WHERE description = 'Added new sensor to field sensors'
   AND FROM_UNIXTIME(datestamp / 1000, '%Y-%m-%d') = '2026-08-06';

-- S8 Dated example 2: valve node 30 after a four-zone configuration (zones = 4) from 2026-06-17: target rates
USE DB1;
SELECT 'S8 node 30, four zones' AS item, pctTarget, COUNT(*) AS readings,
       FROM_UNIXTIME(MIN(DATESTAMP)) AS first_seen, FROM_UNIXTIME(MAX(DATESTAMP)) AS last_seen
  FROM KZ_NODE_DATA
 WHERE deviceID = 30 AND totalZones = 4 AND DATESTAMP BETWEEN UNIX_TIMESTAMP('2026-06-17') AND UNIX_TIMESTAMP('2026-06-20')
 GROUP BY pctTarget ORDER BY first_seen;

-- S9 Alert sign-ups that no scheduled job served at the audit (the crontab check is in live_and_files.sh)
SELECT 'S9 Cercospora (CLS) alert sign-ups' AS item, COUNT(*) AS total, SUM(IS_ACTIVE = 1) AS active FROM DB1.CLS_ALERT;
SELECT 'S9 irrigation alert sign-ups' AS item, COUNT(*) AS total, SUM(isActive = 1) AS active,
       MAX(lastSent) AS last_sent FROM DB2.irrigationSchedulingNotification;

-- S10 Readings outside every installation period (about 5 million valid METOS readings): computed on the next
--     version's load of the extract, see v3_staging.sql.

-- S11 Installation records, fields with an installation, and the first installation year (Section 7.3).
--     Records created before the extract time (createdAt is set by the database; none is empty in the extract).
--     Years are split in UTC (SET time_zone above).
SELECT COUNT(*) AS installation_records, COUNT(DISTINCT fieldId) AS fields_with_an_installation,
       MIN(YEAR(FROM_UNIXTIME(installDate/1000))) AS first_year
  FROM DB2.FieldSensor WHERE createdAt IS NULL OR createdAt < '2026-11-07';

-- S12 Installations and fields by installation year (Sections 7.3 and 7.4)
SELECT YEAR(FROM_UNIXTIME(installDate/1000)) AS yr, COUNT(*) AS installations,
       COUNT(DISTINCT fieldId) AS fields
  FROM DB2.FieldSensor WHERE createdAt IS NULL OR createdAt < '2026-11-07'
 GROUP BY yr ORDER BY yr;
