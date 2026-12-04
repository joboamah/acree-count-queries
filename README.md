# Count queries for the ACREE paper

> Public copy: no production data, credentials or server paths. The extract itself is production data and is not
> part of this repository; the scripts read it from `EXTRACT_DIR`.

Queries for every number in Table 7 (inventory of the production database) and in the sections on stored
settings (G2) and use (G3). Each number below names the query that gives it and the result of the last run.

## Sources

| Source | What it is | Used for |
|---|---|---|
| **Extract** | Read-only copy of the v2 production MariaDB (DB1, DB2) taken by the v3 migration scripts, kept as TSV files on the server (production data: not in this repository; point `EXTRACT_DIR` at it). Taken in parts: users, farms, fields, installation records, memberships and field settings on **2026-11-07 05:21–05:24 UTC**; telemetry rows counted on **2026-11-06** (extract log); the upload-folder inventory and the remaining tables on **2026-11-10**. | Most counts |
| **v3 staging** | The extract as loaded into v3 (PostgreSQL). Kept in step with v2 since 2026-11-10 (D55), so queries are limited to data before the extract time. | Readings outside installation periods |
| **Live MariaDB** | The production database today. | Number of tables, database size |
| **Access log** | The web server's access log of the v2 site, kept **14 days**. | Uploads and page requests (the paper's ranges are no longer on the server) |
| **Migration log** | `docs/migration-log.md` of the v3 migration. | Recorded results of the log counts |

## Files

| File | Runs on | Contents |
|---|---|---|
| `load_extract.sh` | the server holding the extract (Docker) | Restores the needed extract tables into a throwaway MariaDB 10.6 container `acree-extract-counts` |
| `extract_schema.sql` | (used by the loader) | Structure only of those 18 tables; no data, and without the password and device-secret columns |
| `query.sh` | same | Runs one SQL file against the restored extract |
| `sql/table7.sql` | restored extract | Table 7 items T7.1–T7.7 |
| `sql/settings_section.sql` | restored extract | Settings section S1–S9 |
| `sql/use_section.sql` | restored extract | Use section U2–U4 |
| `sql/v3_staging.sql` | v3 staging (PostgreSQL) | Readings outside every installation period (S10) |
| `live_and_files.sh` | the v2 server | Number of tables, telemetry rows as extracted, database size, stored files, alert jobs in the crontab, and request counts from the access log for a date range |

```bash
export EXTRACT_DIR=/path/to/extract        # the extract's TSV files
./load_extract.sh                            # about 1 minute (needs Docker)
./query.sh sql/table7.sql
./query.sh sql/settings_section.sql
./query.sh sql/use_section.sql
psql "$DATABASE_URL" -f sql/v3_staging.sql   # DATABASE_URL: the v3 staging database
./live_and_files.sh                          # live MariaDB (mysql client config), extract files, crontab
ACCESS_LOGS='/path/to/access.log*' ./live_and_files.sh logs 2026-11-21 2026-12-03   # any range still in the logs
docker rm -f acree-extract-counts            # when done
```

Conventions: `FieldSensor.installDate` / `removalDate` are epoch milliseconds (UTC), and a missing removal date means
the device is still installed. Devices are identified by sensor type and device code, with MariaDB's own comparison
(case-insensitive, trailing spaces ignored). User roles: `F` farmer, `P` research team (PHREC), `A` administrator, `G` guest.

## Table 7 — results (run 2026-12-04)

| Item | Paper | Result | Query |
|---|---|---|---|
| User records | 268: farmer 230, research team 16, administrator 15, guest 7 | same | T7.1 |
| Farms | 59 | 59 | T7.2 |
| Fields | 226 | 226 | T7.3 |
| User–farm memberships | 106, held by 87 user records (77 not administrators); 181 with none | same (99 assigned users + owners + affiliates) | T7.4 |
| Devices | 365 | 365 by sensor type and code (363 by code alone) | T7.5 |
| Installation records | 546 (2 exact duplicates) | same | T7.6 |
| Active installations | 72 on 35 fields at 2026-11-07 05:24 UTC; 87 on 2026-07-07 | same (87 on 38 fields) | T7.7 |
| Tables in the telemetry database | 49 | 49 (DB2: 65) | `live_and_files.sh` T7.8 |
| Rows in the telemetry tables | 8.46 million, 23 tables, 2026-11-06 | 8,457,764 | `live_and_files.sh` T7.9 (from the extract log) |
| Database size | DB1 5.44 GB; DB2 1.23 GB | same, **but measured on the live database on 2026-12-04**, not from the extract | `live_and_files.sh` T7.10 |
| Stored files | 13,378 files; 5.64 GB; inventory 2026-11-10 | same (13,260 JPEG, 99 PNG, 3 HEIC, 16 other) | `live_and_files.sh` T7.11 |

## Settings section (G2) — results

| Statement | Result | Query |
|---|---|---|
| 546 installation records, two exact duplicates, 365 devices | same | S1 |
| 544 distinct records, 179 further installations | 544; 544 − 365 = 179 | S1 |
| 72 active on 35 fields at the extract time; 87 on July 7 | same | T7.7 |
| 22 records overlapped in time with a record of the same device for another field | 22 records, 10 devices | S3 |
| One pivot GPS tracker linked to three fields from 2019 to 2025 | **four fields**: `oyster_tracker_1` on fields 57, 10, 11 and 58, all 2019-04-11 to 2025-05-18 | S4 |
| 18 irrigation zones on 7 field configurations | **18 zones on 5 fields**; 7 fields have VRI enabled (`hasKZValve`), which is the migration log's "7 VRI field configs" | S5 |
| Five values that can be changed per field | five `useDefault…` flags; 17 of 210 profiles change at least one | S6 |
| 12 Dragino sensors registered on 2026-08-06, installation date 2026-07-09 | 12 records on field 9 dated 2026-07-09; 12 registrations in the activity log on 2026-08-06 | S7 |
| Valve node with four zones from 2026-06-17 reported targets of 100, 80 and 60 % | node 30: 100 % from 2026-06-17 23:15, 80 % from 06-19 04:46, 60 % from 06-19 09:08 (UTC) | S8 |
| About 5 million valid METOS readings outside every installation period | 5,153,631 | `sql/v3_staging.sql` |
| Cercospora and irrigation alert sign-ups produced no messages at the audit; neither job scheduled | 97 Cercospora sign-ups (all active), 13 irrigation sign-ups (7 active); no crontab line for `cls-alert.py`, `schedule_alerts.py` commented out. The irrigation job last sent on 2026-09-26, so it stopped running some time after that, before the audit. | S9, `live_and_files.sh` S9 |

## Use section (G3) — results

| Statement | Result | Source |
|---|---|---|
| Nov 3–11, 2026: 127,220 uploads: bud camera 68,107, thermal camera 21,245, weed-camera GPS 21,235, Dragino via TTN 9,966, lawn 6,307, ZENTRA 360 | recorded in the migration log (2026-11-11 entry, D74): Dragino 9,966 = sensors 9,016 + lidar 950; sum 127,220 | access log, `live_and_files.sh logs` (the Nov 3–11 log is no longer on the server) |
| Oct 29 – Nov 12: lawn-irrigation tool ~6,200 sensor-data requests, crop water use page ~100, four small tools 2–4 each | recorded in the migration log (D92: "lawn ~6,200 sensor calls and 111 reads; crop water ~100 calls; small tools 2–4 calls each"); cannot be recounted | access log |
| Language-model interpretation last used in May 2026 | 127 uses, 2024-11-08 to **2026-05-31** | U2 |
| Disease indices not computed since the 2024 season | last season with values: 2024 (11,017 daily rows, 68 devices). 2025 has 364 rows for one device, all zero | U3 |
| 268 user records | 268 | T7.1 |
| Research plots and commercial farms in five states | **fields: two states** (Nebraska 205, Florida 21, by coordinates). Five states only with the Cercospora monitoring stations: Nebraska 66, Colorado 24, Montana 23, Wyoming 15, plus the Florida fields | U4 |

## Points to correct or word carefully in the paper

1. **Extract date.** Table 7 says "the extract of November 6, 2026". The core tables (users, farms, fields,
   installations, memberships) were extracted on **November 7, 05:21–05:24 UTC**; the telemetry rows on November 6;
   the file inventory on November 10. Suggested: "an extract of the production database taken November 6–10, 2026".
2. **Database size.** Table 7 says it was "reported by the first author from the extract". The extract holds no size.
   5.44 GB and 1.23 GB were measured on the live database on **December 4, 2026**.
3. **GPS tracker.** The tracker linked from 2019 to 2025 was linked to **four** fields, at the same time.
4. **Irrigation zones.** 18 zones were on **5** fields; 7 fields had variable-rate irrigation enabled.
5. **Five states.** The fields are in **Nebraska and Florida** only. Five states hold only when the disease-monitoring
   stations (Colorado, Montana, Wyoming) are counted. Say "devices in five states" or "fields in two states".
6. **Lawn tool, about 6,200 requests.** It can no longer be checked against the log. It is close to the number of
   uploads the lawn sensors themselves sent (6,307 in Nov 3–11), so check whether it counts sensor uploads or
   requests from users of the tool; the same log entry gives 111 reads.
7. **Alert jobs.** The irrigation alert job did run until at least 2026-09-26; "not scheduled at the audit" is right,
   "never scheduled" would not be.
