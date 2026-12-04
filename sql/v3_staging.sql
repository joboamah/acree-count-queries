-- Readings outside every installation period (settings section: "about 5 million valid METOS readings").
-- This needs the extract as loaded into v3 (devices matched to installations, readings per metric), so it runs on the
-- v3 staging database, not on the restored v2 tables. It is the query of etl/report/040_telemetry.sql (acree-system),
-- which reported 5,153,631 METOS readings for the load of 2026-11-06 (report staging-telemetry-20261106T232009Z.txt).
-- Staging has been kept in step with v2 since then (D55), so the readings are limited to those before the extract
-- time; installation periods may have changed since, so a rerun can differ slightly from the recorded value.
--
--   psql "$DATABASE_URL" -f sql/v3_staging.sql        # DATABASE_URL: the v3 staging database
--
-- A reading counts when its device has at least one installation, quality is 0 (valid), and no installation of the
-- device covers its hour.
SELECT t.key AS device_type, sum(h.samples) AS valid_readings_outside_installations
  FROM telemetry.reading_hourly h
  JOIN device.device d ON d.id = h.device_id
  JOIN device.device_type t ON t.id = d.device_type_id
 WHERE h.bucket < timestamptz '2026-11-06 22:30:00+00'
   AND EXISTS (SELECT 1 FROM device.installation i WHERE i.device_id = h.device_id AND i.deleted_at IS NULL)
   AND NOT EXISTS (SELECT 1 FROM device.installation i
                    WHERE i.device_id = h.device_id AND i.deleted_at IS NULL
                      AND i.period && tstzrange(h.bucket, h.bucket + interval '1 hour'))
 GROUP BY 1 ORDER BY 2 DESC;
