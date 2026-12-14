-- Counts on use (Sections 6.1.2 and 7.4 of the paper) that come from the database.
-- Run against the restored extract: ./query.sh sql/use_section.sql
-- The request count from the web server's access log (uploads, November 3-11, 2026) is in live_and_files.sh; that
-- log is kept 14 days and no longer exists, so its recorded result is in README.md.

SET time_zone = '+00:00';

-- U1 User records: see T4.1 in table4.sql (268).

-- U2 Language-model interpretation (AI insights): first use, last use and number of uses stored (not reported in the paper)
SELECT 'U2 AI insights' AS item, COUNT(*) AS uses, FROM_UNIXTIME(MIN(datestamp)) AS first_use,
       FROM_UNIXTIME(MAX(datestamp)) AS last_use
  FROM DB2.AILog;

-- U3 Cercospora disease index: rows per season and how many carry a value above zero (Section 6.1.2).
--     2025 has one row per day for one device, all zero: the last season with computed values is 2024.
SELECT 'U3 Cercospora index' AS item, YEAR(DATE) AS season, COUNT(*) AS daily_rows,
       COUNT(DISTINCT DEVICE_ID) AS devices, SUM(DISEASE_INDEX > 0) AS rows_above_zero,
       SUM(DISEASE_INDEX = 0) AS zero_rows, SUM(DISEASE_INDEX < 0) AS negative_rows,
       SUM(DISEASE_INDEX IS NULL) AS missing_rows,
       MIN(DATE) AS first_day, MAX(DATE) AS last_day
  FROM DB1.DAILY_CERCOS_DISEASE_INDEX1
 GROUP BY YEAR(DATE) ORDER BY season;

-- U4 States (Section 7.4). Fields by their coordinates (state boxes; the 3 "Nebraska City" fields have placeholder
--     coordinates 40.00 N, 95.00 W just east of the box and are counted as Nebraska from their location text).
SELECT 'U4 fields by state' AS item,
       CASE WHEN lat BETWEEN 39.99 AND 43.01 AND lng BETWEEN -104.06 AND -95.30 THEN 'Nebraska'
            WHEN location LIKE 'Nebraska City%' THEN 'Nebraska'
            WHEN lat BETWEEN 24.40 AND 31.10 AND lng BETWEEN -87.70 AND -79.90 THEN 'Florida'
            ELSE 'other' END AS state,
       COUNT(*) AS fields
  FROM DB2.FarmFields GROUP BY state;
-- U4 Production check of December 9, 2026. Preserve the original classification rule.
-- Each row is a station-season entry. The Nebraska fallback includes unmatched locations.
SELECT 'U4 Cercospora station-season rows by state' AS item,
       CASE WHEN LOCATION REGEXP '(-|, ?| - ?)(CO|COLORADO|Colorado)$' OR LOCATION LIKE '%CO' THEN 'Colorado'
            WHEN LOCATION REGEXP '(-|, ?| - ?)(MT|Montana)$' OR LOCATION LIKE '%Montana%' THEN 'Montana'
            WHEN LOCATION REGEXP '(-|, ?| - ?)(WY|Wyoming)$' THEN 'Wyoming'
            ELSE 'Nebraska' END AS state,
       COUNT(*) AS station_season_rows
  FROM DB1.CERCOSPORA_DEVICE_IDS GROUP BY state;

-- Optional diagnostic, independent of the U4 totals. Group the original Nebraska fallback
-- by the final state token after trimming whitespace and punctuation. No location text or IDs
-- are returned. A suffix is a clue for local review, not proof of the true state.
SELECT 'U4 fallback check' AS item,
       CASE WHEN suffix_text REGEXP '(^|[^A-Z])(MT|MONTANA)$' THEN 'MT suffix'
            WHEN suffix_text REGEXP '(^|[^A-Z])(CO|COLORADO)$' THEN 'CO suffix'
            WHEN suffix_text REGEXP '(^|[^A-Z])(WY|WYOMING)$' THEN 'WY suffix'
            WHEN suffix_text REGEXP '(^|[^A-Z])(NE|NEBRASKA)$' THEN 'NE suffix'
            ELSE 'No recognized suffix' END AS suffix_group,
       COUNT(*) AS station_season_rows
  FROM (SELECT REGEXP_REPLACE(UPPER(COALESCE(LOCATION,'')), '[^A-Z]+$', '') AS suffix_text
          FROM DB1.CERCOSPORA_DEVICE_IDS
         WHERE NOT (LOCATION REGEXP '(-|, ?| - ?)(CO|COLORADO|Colorado)$' OR LOCATION LIKE '%CO'
                 OR LOCATION REGEXP '(-|, ?| - ?)(MT|Montana)$' OR LOCATION LIKE '%Montana%'
                 OR LOCATION REGEXP '(-|, ?| - ?)(WY|Wyoming)$')) AS fallback_rows
 GROUP BY suffix_group ORDER BY suffix_group;

-- U5 Farmer accounts with at least one logged action, by year (Section 7.4). Production cutoff for logged actions:
--     1794034800000 is November 7, 2026, 00:00 Mountain time, in epoch milliseconds. Years are split in UTC
--     (SET time_zone above). The activity log starts on June 15, 2021; deleted accounts are not counted.
SELECT YEAR(FROM_UNIXTIME(CAST(a.datestamp AS UNSIGNED)/1000)) AS yr,
       COUNT(DISTINCT a.userId) AS farmer_accounts_with_activity
  FROM DB2.activities a JOIN DB2.Users u ON u.id = a.userId
 WHERE u.userType = 'F' AND a.datestamp REGEXP '^[0-9]+$'
   AND CAST(a.datestamp AS UNSIGNED) < 1794034800000
 GROUP BY yr ORDER BY yr;
