# Count queries for the ACREE paper

> Public copy: no production data, credentials or server paths. The extract itself is production data and is not
> part of this repository; the scripts read it from `EXTRACT_DIR`.

Queries for the numbers in Table 4 (inventory of the production database) and for the counts in Sections 6.1.2,
6.3, 7.3 and 7.4 of the paper. The tables identify the source of each reported result.

The three revised SQL files were tested on synthetic data using MariaDB 10.6.28. The private
November extract was unavailable for this check. The results below come from the dated records
described here. A new run on the extract remains to be verified.

## Sources

| Source                        | What it is                                                                                                                                                                                                                                                                                                                                                                                                                                                                           | Used for                                                                     |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------- |
| **Extract**                   | Read-only copy of the production system's MariaDB (DB1, DB2) taken by the migration scripts of the next version, kept as TSV files on the server (production data: not in this repository; point `EXTRACT_DIR` at it). Taken in parts: users, farms, fields, installation records, memberships and field settings on **2026-11-07 05:21–05:24 UTC**; telemetry rows counted on **2026-11-06** (extract log); the upload-folder inventory and the remaining tables on **2026-11-10**. | Most counts                                                                  |
| **Live MariaDB**              | The production database today.                                                                                                                                                                                                                                                                                                                                                                                                                                                       | Number of tables, database size, dated checks below                                              |
| **Access log**                | The web server's access log of the production system's site, kept **14 days**.                                                                                                                                                                                                                                                                                                                                                                                                       | Uploads (the paper's range, November 3–11, 2026, is no longer on the server) |
| **Audit record (not public)** | The record kept during the migration to the next version.                                                                                                                                                                                                                                                                                                                                                                                                                            | Recorded result of the log count                                             |

## Files

| File                       | Runs on                                 | Contents                                                                                                                            |
| -------------------------- | --------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `load_extract.sh`          | the server holding the extract (Docker) | Restores the needed extract tables into a throwaway MariaDB 10.6 container `acree-extract-counts`                                   |
| `extract_schema.sql`       | (used by the loader)                    | Structure only (no data) of the tables the count queries need; columns that no query uses are left out.                             |
| `query.sh`                 | same                                    | Runs one SQL file against the restored extract                                                                                      |
| `sql/table4.sql`           | restored extract                        | Table 4 items T4.1–T4.5                                                                                                             |
| `sql/settings_section.sql` | restored extract                        | Stored settings S1, S5–S9; installation records in total and by year S11–S12 (Sections 6.1.2, 7.3, 7.4)                             |
| `sql/use_section.sql`      | restored extract                        | Use U2–U5 (Sections 6.1.2, 6.3, 7.4)                                                                                                |
| `live_and_files.sh`        | the production system's server          | Number of tables, telemetry rows as extracted, database size, stored files, and request counts from the access log for a date range |

Use Bash 4 or later and Docker. The loader replaces the disposable container named
`acree-extract-counts`. Check that it is safe to replace this container before loading.
Verify the restored table counts against the source files before interpreting any results.
Keep the extract and detailed outputs, including device codes, private.

```bash
chmod u+x load_extract.sh query.sh live_and_files.sh
export EXTRACT_DIR=/path/to/extract        # the extract's TSV files
./load_extract.sh                            # about 1 minute (needs Docker)
./query.sh sql/table4.sql
./query.sh sql/settings_section.sql
./query.sh sql/use_section.sql
./live_and_files.sh                          # live MariaDB (mysql client config), extract files
ACCESS_LOGS='/path/to/access.log*' ./live_and_files.sh logs 2026-11-21 2026-12-03   # any range still in the logs; needs endpoints.local
docker rm -f acree-extract-counts            # when done
```

`live_and_files.sh logs` counts the request paths listed in `endpoints.local` (not in this repository: it names the
production server's receivers and pages). One path per line: `upload /path/receiver.php` counts POST requests,
`page /path/page.php` requests of any method; `ENDPOINTS_FILE` points elsewhere.

## Dates and definitions

The annual figures in S12 and U5 come from production queries run on December 7–8, 2026.
The December 9 production check also reproduced the U5 counts. S11 and S12 select installation
records created before November 7, retaining records with a missing creation time. U5 counts
distinct farmer accounts linked to actions before November 7 at midnight Mountain time
(07:00 UTC). Accounts deleted before the production query are absent. The supplied scripts
group years in UTC. The November snapshot and the later production queries can differ in
account membership and in coverage near a cutoff. Report any rerun separately from the dated results.

Installation and removal times are in epoch milliseconds. S1 counts stored records and checks for
duplicates. It does not assign readings at a boundary shared by two installation periods.
User roles are F (farmer), P (research team), A (administrator) and G (guest).

## Table 4 — results (run 2026-12-08)

| Item                             | Statement in the revised paper                               | Result                                            | Query                                           |
| -------------------------------- | ------------------------------------------------------------ | ------------------------------------------------- | ----------------------------------------------- |
| User records                     | 268: farmer 230, research team 16, administrator 15, guest 7 | same                                              | T4.1                                            |
| Farms                            | 59                                                           | 59                                                | T4.2                                            |
| Fields                           | 226                                                          | 226                                               | T4.3                                            |
| User records linked to a farm    | 87 (77 not administrators)                                   | same (assigned users, farm owners and affiliates) | T4.4                                            |
| Sensor types                     | 20, in 546 installation records                              | 20; 546                                           | T4.5                                            |
| Tables in the telemetry database | 49                                                           | 49 (DB2: 65)                                      | `live_and_files.sh` T4.6                        |
| Raw-reading rows (23 of 49 tables)     | 8.46 million, 23 tables, 2026-11-06                          | 8,457,764                                         | `live_and_files.sh` T4.7 (from the extract log) |
| Database size                    | DB1 5.44 GB; DB2 1.23 GB                                     | same, measured on the live database on 2026-12-04 | `live_and_files.sh` T4.8                        |
| Stored files                     | 13,378 files; 5.64 GB; inventory 2026-11-10                  | same (13,260 JPEG, 99 PNG, 3 HEIC, 16 other)      | `live_and_files.sh` T4.9                        |

## Stored settings (Section 7.3) — results

| Statement in the revised paper                                                                                                                                                         | Result                                                                                     | Query |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ | ----- |
| Stored installation records, including duplicates | 546 records, 544 distinct by the S1 grouping | S1 |
| 546 installation records on 123 fields, first in 2019                                                                                                                                  | 546; 123; 2019                                                                             | S11   |
| Installations and fields by installation year: 2019: 5 and 5; 2020: 36 and 12; 2021: 51 and 29; 2022: 116 and 48; 2023: 81 and 35; 2024: 53 and 29; 2025: 104 and 40; 2026: 100 and 39 | same                                                                                       | S12   |
| 18 zones on 5 fields; 7 fields had variable-rate irrigation enabled                                                                                                                    | 18 zones on 5 fields; 7 fields have variable-rate irrigation enabled (`hasKZValve`)        | S5    |
| 17 of 210 field profiles used a value of their own for at least one scheduler setting                                                                                                  | 17 of 210 (five `useDefault…` flags per profile)                                           | S6    |
| 12 Dragino sensors registered on 2026-08-06, installation date 2026-07-09                                                                                                              | 12 records on field 9 dated 2026-07-09; 12 registrations in the activity log on 2026-08-06 | S7    |
| Valve node with four zones from 2026-06-17 reported targets of 100, 80 and 60 %                                                                                                        | node 30: 100 % from 2026-06-17 23:15, 80 % from 06-19 04:46, 60 % from 06-19 09:08 (UTC)   | S8    |
| 97 subscriptions to the Cercospora text alert on record in November 2026 (Section 6.1.2)                                                                                               | 97 (all active)                                                                            | S9    |

## Use (Sections 6.1.2, 6.3 and 7.4) — results

| Statement in the revised paper                                                                                                                                       | Result                                                                                                                                                             | Source                                                                                  |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------- |
| November 3–11, 2026: production devices and vendor services sent 127,220 uploads                                                                                     | 127,220, recorded in the audit record (not public), 2026-11-11 entry                                                                                               | access log, `live_and_files.sh logs` (the November 3–11 log is no longer on the server) |
| Language-model interpretation: 127 uses, November 8, 2024 to May 31, 2026                                                                                            | 127 uses, 2024-11-08 to 2026-05-31                                                                                                                                 | U2                                                                                      |
| The Cercospora index was computed for the 2020–2024 seasons; the only later values are daily zeros stored for one device in 2025 (Section 6.1.2)                     | last season with values: 2024 (11,017 daily rows, 68 devices). 2025 has 364 rows for one device, all zero                                                          | U3                                                                                      |
| 268 user records                                                                                                                                                     | 268                                                                                                                                                                | T4.1                                                                                    |
| Farmer accounts with at least one logged action, by year: 2021: 7, 2022: 18, 2023: 12, 2024: 7, 2025: 56, 2026: 106 (actions before November 7, 2026, Mountain time) | same                                                                                                                                                               | U5                                                                                      |
| Project locations in Nebraska, Colorado, Wyoming, Montana and Florida (Section 7.4) | Fields by location, 205 in Nebraska and 21 in Florida. Cercospora station-season rows by state (all seasons), Nebraska 66, Colorado 24, Montana 23, Wyoming 15. | U4, production check on December 9, 2026 |

The December 9 U4 query counted 128 rows in the Cercospora device list across all seasons.
A station can appear in multiple seasons. The query checks the location text for Colorado,
Montana or Wyoming and assigns all remaining rows to Nebraska. That last group can include
unrecognized labels. These are the results of that classification rule on the production
database. They are neither independently verified station locations nor a count for the 2023 map.
The separate diagnostic after U4 groups fallback rows by suffix without disclosing location text.
It does not change the December 9 classification or its totals.

## Licence

MIT: see LICENSE.
