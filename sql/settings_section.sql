-- Stored settings (Section 7.3 of the paper): counts and dated examples.
-- Run against the restored extract: ./query.sh sql/settings_section.sql
-- installDate / removalDate are epoch milliseconds. These queries count installation records.
-- They do not test how an observation at a shared endpoint is assigned.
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

-- S5 Variable-rate irrigation: zones, and the fields that have them (field configurations)
--     The 7 field configurations are the fields with VRI enabled (FarmFields.hasKZValve = 1), which is what the next
--     version loads as field configurations; the zones themselves are on 5 of those fields.
SELECT 'S5 VRI zones' AS item, COUNT(*) AS zones, COUNT(DISTINCT fieldId) AS fields_with_zones FROM KZMapBoundaries;
SELECT 'S5 VRI-enabled fields (field configurations)' AS item, COUNT(*) AS fields,
       SUM(NULLIF(TRIM(KZGatewayId), '') IS NOT NULL OR NULLIF(TRIM(fieldKZNodeIDs), '') IS NOT NULL) AS with_gateway_or_nodes
  FROM FarmFields WHERE hasKZValve = 1;
SELECT 'S5 zones per field' AS item, fieldId, COUNT(*) AS zones FROM KZMapBoundaries GROUP BY fieldId;

-- S6 Scheduler settings per field: profiles that use a value of their own for at least one of the five settings
--     that can be changed (permanentFieldInfo.useDefaults flags)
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

-- S9 Subscriptions to the Cercospora text alert on record (Section 6.1.2: 97 in November 2026)
SELECT 'S9 Cercospora (CLS) alert subscriptions' AS item, COUNT(*) AS total, SUM(IS_ACTIVE = 1) AS active FROM DB1.CLS_ALERT;

-- S11 Installation records, fields with an installation, and the first installation year (Section 7.3).
--     Records created before the November 7 reporting cutoff (createdAt is set by the database; none is empty in the extract).
--     Years are split in UTC (SET time_zone above).
SELECT COUNT(*) AS installation_records, COUNT(DISTINCT fieldId) AS fields_with_an_installation,
       MIN(YEAR(FROM_UNIXTIME(installDate/1000))) AS first_year
  FROM DB2.FieldSensor WHERE createdAt IS NULL OR createdAt < '2026-11-07';

-- S12 Installations and fields by installation year (Sections 7.3 and 7.4)
SELECT YEAR(FROM_UNIXTIME(installDate/1000)) AS yr, COUNT(*) AS installations,
       COUNT(DISTINCT fieldId) AS fields
  FROM DB2.FieldSensor WHERE createdAt IS NULL OR createdAt < '2026-11-07'
 GROUP BY yr ORDER BY yr;
