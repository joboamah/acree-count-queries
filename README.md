# Count queries for the ACREE paper

> Public copy: no production data, credentials or server paths. The extract itself is production data and is not
> part of this repository; the scripts read it from `EXTRACT_DIR`.

Queries for every number in Table 7 (inventory of the production database) and in the sections on stored
settings (G2) and use (G3). Each number below names the query that gives it and the result of the last run.

## Sources

| Source | What it is | Used for |
|---|---|---|
| **Extract** | Read-only copy of the production system's MariaDB (DB1, DB2) taken by the migration scripts of the next version, kept as TSV files on the server (production data: not in this repository; point `EXTRACT_DIR` at it). Taken in parts: users, farms, fields, installation records, memberships and field settings on **2026-11-07 05:21–05:24 UTC**; telemetry rows counted on **2026-11-06** (extract log); the upload-folder inventory and the remaining tables on **2026-11-10**. | Most counts |
| **Staging database of the next version** | The extract as loaded into the next version (PostgreSQL). Kept in step with the production system since 2026-11-10, so queries are limited to data before the extract time. | Readings outside installation periods |
| **Live MariaDB** | The production database today. | Number of tables, database size |
| **Access log** | The web server's access log of the production system's site, kept **14 days**. | Uploads and page requests (the paper's ranges are no longer on the server) |
| **Audit record (not public)** | The record kept during the migration to the next version. | Recorded results of the log counts |

## Files

| File | Runs on | Contents |
|---|---|---|
| `load_extract.sh` | the server holding the extract (Docker) | Restores the needed extract tables into a throwaway MariaDB 10.6 container `acree-extract-counts` |
| `extract_schema.sql` | (used by the loader) | Structure only (no data) of the tables the count queries need; columns that no query uses are left out. |
| `query.sh` | same | Runs one SQL file against the restored extract |
| `sql/table7.sql` | restored extract | Table 7 items T7.1–T7.7 |
| `sql/settings_section.sql` | restored extract | Settings section S1–S9 |
| `sql/use_section.sql` | restored extract | Use section U2–U4 |
| `sql/v3_staging.sql` | staging database of the next version (PostgreSQL) | Readings outside every installation period (S10) |
| `live_and_files.sh` | the production system's server | Number of tables, telemetry rows as extracted, database size, stored files, alert jobs in the crontab, and request counts from the access log for a date range |

```bash
export EXTRACT_DIR=/path/to/extract        # the extract's TSV files
./load_extract.sh                            # about 1 minute (needs Docker)
./query.sh sql/table7.sql
./query.sh sql/settings_section.sql
./query.sh sql/use_section.sql
psql "$DATABASE_URL" -f sql/v3_staging.sql   # DATABASE_URL: the next version's staging database
./live_and_files.sh                          # live MariaDB (mysql client config), extract files, crontab
ACCESS_LOGS='/path/to/access.log*' ./live_and_files.sh logs 2026-11-21 2026-12-03   # any range still in the logs; needs endpoints.local
docker rm -f acree-extract-counts            # when done
```

`live_and_files.sh logs` counts the request paths listed in `endpoints.local` (not in this repository: it names the
production server's receivers and pages). One path per line: `upload /path/receiver.php` counts POST requests,
`page /path/page.php` requests of any method; `ENDPOINTS_FILE` points elsewhere.

Conventions: `FieldSensor.installDate` / `removalDate` are epoch milliseconds (UTC), and a missing removal date means
the device is still installed. Devices are identified by sensor type and device code, with MariaDB's own comparison
(case-insensitive, trailing spaces ignored). User roles: `F` farmer, `P` research team (PHREC), `A` administrator, `G` guest.

## Table 7 — results (run 2026-12-04)

| Item | Statement in the revised paper | Result | Query |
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
| Database size | DB1 5.44 GB; DB2 1.23 GB | same, measured on the live database on 2026-12-04 | `live_and_files.sh` T7.10 |
| Stored files | 13,378 files; 5.64 GB; inventory 2026-11-10 | same (13,260 JPEG, 99 PNG, 3 HEIC, 16 other) | `live_and_files.sh` T7.11 |

## Settings section (G2) — results

| Statement in the revised paper | Result | Query |
|---|---|---|
| 546 installation records, two exact duplicates, 365 devices | same | S1 |
| 544 distinct records, 179 further installations | 544; 544 − 365 = 179 | S1 |
| 72 active on 35 fields at the extract time; 87 on July 7 | same | T7.7 |
| 22 records overlapped in time with a record of the same device for another field | 22 records, 10 devices | S3 |
| One pivot GPS tracker linked to four fields from 2019 to 2025 | four fields: `oyster_tracker_1` on fields 57, 10, 11 and 58, all 2019-04-11 to 2025-05-18 | S4 |
| 18 zones on 5 fields; 7 fields had variable-rate irrigation enabled | 18 zones on 5 fields; 7 fields have variable-rate irrigation enabled (`hasKZValve`) | S5 |
| Five values that can be changed per field | five `useDefault…` flags; 17 of 210 profiles use a value of their own for at least one | S6 |
| 12 Dragino sensors registered on 2026-08-06, installation date 2026-07-09 | 12 records on field 9 dated 2026-07-09; 12 registrations in the activity log on 2026-08-06 | S7 |
| Valve node with four zones from 2026-06-17 reported targets of 100, 80 and 60 % | node 30: 100 % from 2026-06-17 23:15, 80 % from 06-19 04:46, 60 % from 06-19 09:08 (UTC) | S8 |
| About 5 million valid METOS readings outside every installation period | 5,153,631 | `sql/v3_staging.sql` |
| Cercospora and irrigation alert sign-ups produced no messages at the audit; neither job scheduled | 97 Cercospora sign-ups (all active), 13 irrigation sign-ups (7 active); no crontab line for `cls-alert.py`, `schedule_alerts.py` commented out. The irrigation job last sent on 2026-09-26, so it stopped running some time after that, before the audit. | S9, `live_and_files.sh` S9 |

## Use section (G3) — results

| Statement in the revised paper | Result | Source |
|---|---|---|
| Nov 3–11, 2026: 127,220 uploads: bud camera 68,107, thermal camera 21,245, weed-camera GPS 21,235, Dragino via TTN 9,966, lawn 6,307, ZENTRA 360 | recorded in the audit record (not public), 2026-11-11 entry: Dragino 9,966 = sensors 9,016 + lidar 950; sum 127,220 | access log, `live_and_files.sh logs` (the Nov 3–11 log is no longer on the server) |
| Oct 29 – Nov 12: lawn-irrigation tool about 6,200 sensor-data calls and 111 reads, crop water use page about 100, four small tools 2–4 each | recorded in the audit record (not public): "lawn ~6,200 sensor calls and 111 reads; crop water ~100 calls; small tools 2–4 calls each"; cannot be recounted | access log |
| Language-model interpretation: 127 uses, November 8, 2024 to May 31, 2026 | 127 uses, 2024-11-08 to 2026-05-31 | U2 |
| Cercospora index last computed for the 2024 season | last season with values: 2024 (11,017 daily rows, 68 devices). 2025 has 364 rows for one device, all zero | U3 |
| 268 user records | 268 | T7.1 |
| 226 fields in Nebraska and Florida; Cercospora stations in Nebraska, Colorado, Montana and Wyoming | fields by coordinates: Nebraska 205, Florida 21. Cercospora station-season rows (one row per station and season): Nebraska 66, Colorado 24, Montana 23, Wyoming 15 | U4 |

## Licence

MIT: see LICENSE.
