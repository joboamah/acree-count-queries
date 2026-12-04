-- Section on use (G3): the counts that come from the database.
-- Run against the restored extract: ./query.sh sql/use_section.sql
-- The request counts from the web server's access log (uploads Nov 3-11, page requests Oct 29 - Nov 12) are in
-- live_and_files.sh; those logs are kept 14 days and no longer exist, so their recorded results are in README.md.

-- U1 User records (pooled operation): see T7.1 in table7.sql (268).

-- U2 Language-model interpretation (AI insights): last use and number of uses stored
SELECT 'U2 AI insights' AS item, COUNT(*) AS uses, FROM_UNIXTIME(MIN(datestamp)) AS first_use,
       FROM_UNIXTIME(MAX(datestamp)) AS last_use
  FROM DB2.AILog;

-- U3 Cercospora disease index: rows per season and how many carry a value above zero.
--     2025 has one row per day for one device, all zero: the last season with computed values is 2024.
SELECT 'U3 Cercospora index' AS item, YEAR(DATE) AS season, COUNT(*) AS daily_rows,
       COUNT(DISTINCT DEVICE_ID) AS devices, SUM(DISEASE_INDEX > 0) AS rows_above_zero,
       MIN(DATE) AS first_day, MAX(DATE) AS last_day
  FROM DB1.DAILY_CERCOS_DISEASE_INDEX1
 GROUP BY YEAR(DATE) ORDER BY season;

-- U4 States. Fields by their coordinates (state boxes; the 3 "Nebraska City" fields have placeholder coordinates
--     40.00 N, 95.00 W just east of the box and are counted as Nebraska from their location text).
SELECT 'U4 fields by state' AS item,
       CASE WHEN lat BETWEEN 39.99 AND 43.01 AND lng BETWEEN -104.06 AND -95.30 THEN 'Nebraska'
            WHEN location LIKE 'Nebraska City%' THEN 'Nebraska'
            WHEN lat BETWEEN 24.40 AND 31.10 AND lng BETWEEN -87.70 AND -79.90 THEN 'Florida'
            ELSE 'other' END AS state,
       COUNT(*) AS fields
  FROM DB2.FarmFields GROUP BY state;
--     Disease-monitoring stations (Cercospora device list) by the state named in their location text
SELECT 'U4 Cercospora stations by state' AS item,
       CASE WHEN LOCATION REGEXP '(-|, ?| - ?)(CO|COLORADO|Colorado)$' OR LOCATION LIKE '%CO' THEN 'Colorado'
            WHEN LOCATION REGEXP '(-|, ?| - ?)(MT|Montana)$' OR LOCATION LIKE '%Montana%' THEN 'Montana'
            WHEN LOCATION REGEXP '(-|, ?| - ?)(WY|Wyoming)$' THEN 'Wyoming'
            ELSE 'Nebraska' END AS state,
       COUNT(*) AS stations
  FROM DB1.CERCOSPORA_DEVICE_IDS GROUP BY state;
