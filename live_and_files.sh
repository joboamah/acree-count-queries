#!/usr/bin/env bash
# Counts that do not come from the restored extract tables: number of DB1 tables, telemetry rows as extracted,
# database size, stored files, the alert jobs' schedule, and request counts from the web server's access log.
# Read-only: it only reads MariaDB metadata, the extract folder, the crontab and the logs. Run it on the server that
# hosts the production database, as a user that can read them. The `mysql` client must reach that MariaDB (its own
# configuration, e.g. ~/.my.cnf).
#
#   EXTRACT_DIR=/path/to/extract ./live_and_files.sh                          # all sections
#   ACCESS_LOGS='/path/to/site-access.log*' ./live_and_files.sh logs 2026-11-03 2026-11-11   # requests in a date range
#
# The `logs` section reads the request paths to count from ENDPOINTS_FILE (default: endpoints.local next to this
# script; not in the repository). One path per line, prefixed by its kind; # starts a comment:
#   upload /path/to/device_receiver.php     counts POST requests (data uploads from devices)
#   page   /path/to/tool_page.php           counts requests of any method
set -euo pipefail
section() { printf '\n== %s\n' "$1"; }

core() {
  : "${EXTRACT_DIR:?set EXTRACT_DIR to the folder with the extract TSV files}"
  section "T7.8 Tables in the telemetry database (DB1), and in DB2 (live MariaDB, $(date -u +%F))"
  mysql -N -e "SELECT table_schema, COUNT(*) FROM information_schema.TABLES
               WHERE table_schema IN ('DB1','DB2') AND table_type = 'BASE TABLE' GROUP BY table_schema"

  section "T7.9 Rows in the telemetry tables as extracted on 2026-11-06 (23 tables of raw readings)"
  # The extract script logged the row count of every extracted table; this is that log, not a new count.
  grep -E '^\s+DB1\.' "$EXTRACT_DIR/telemetry-run.log" | awk '{print "  " $1, $(NF-1)} {s += $(NF-1)} END {print "  total", s, "rows in", NR, "tables"}'
  echo "  (extract log written $(stat -c %y "$EXTRACT_DIR/telemetry-run.log" | cut -c1-16) UTC)"

  section "T7.10 Database size: data + indexes (live MariaDB, measured $(date -u '+%F %H:%M') UTC, not at the extract)"
  mysql -N -e "SELECT table_schema, ROUND(SUM(data_length + index_length) / 1e9, 2) AS GB
               FROM information_schema.TABLES WHERE table_schema IN ('DB1','DB2') GROUP BY table_schema"

  section "T7.11 Stored files: upload-folder inventory of 2026-11-10 (DB2.MediaFiles in the extract)"
  # columns: folder, file name, path, size in bytes, sha256, media type, modified (epoch)
  awk -F'\t' '{n++; b += $4; t[$6]++; f[$1]++} END {
      printf "  %d files, %.2f GB\n", n, b / 1e9
      for (k in t) printf "  type %-26s %d\n", k, t[k]
      for (k in f) printf "  folder %-24s %d\n", k, f[k] }' "$EXTRACT_DIR/DB2.MediaFiles.tsv"

  section "S9 Alert jobs in root's crontab (Cercospora: cls-alert.py; irrigation: schedule_alerts.py)"
  # A line starting with # is commented out (not scheduled); no line at all means the job was never scheduled.
  crontab -l 2>/dev/null | grep -nE 'cls-alert|cls_alert|schedule_alerts' || echo "  no line for either job"
}

# Request counts from the access log (nginx combined format) for an inclusive date range (UTC). The server keeps 14
# days of logs, so the ranges used in the paper (Nov 3-11 and Oct 29 - Nov 12, 2026) can no longer be recounted;
# their recorded results are in README.md.
logs() {
  local from="${1:?from YYYY-MM-DD}" to="${2:?to YYYY-MM-DD}"
  : "${ACCESS_LOGS:?set ACCESS_LOGS to the web server access log files (a glob)}"
  ENDPOINTS_FILE="${ENDPOINTS_FILE:-$(dirname "$0")/endpoints.local}"
  [[ -r "$ENDPOINTS_FILE" ]] || { echo "no endpoints file: $ENDPOINTS_FILE (see the header of this script)" >&2; exit 2; }
  section "Access log $from .. $to (files: $ACCESS_LOGS)"
  local tmp; tmp=$(mktemp)
  # shellcheck disable=SC2086   # ACCESS_LOGS is a glob
  zcat -f $ACCESS_LOGS | awk -v from="$from" -v to="$to" '
    BEGIN { split("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec", m, " "); for (i = 1; i <= 12; i++) mon[m[i]] = sprintf("%02d", i) }
    { split(substr($4, 2), d, "[/:]"); day = d[3] "-" mon[d[2]] "-" d[1]; if (day < from || day > to) next
      method = substr($6, 2); path = $7; sub(/\?.*/, "", path); print method, path }' > "$tmp"
  local kind path
  echo "-- data uploads (POST) and page requests (any method), paths from $ENDPOINTS_FILE"
  while read -r kind path _; do
    case "$kind" in
      upload) printf "  upload %-46s %d\n" "$path" "$(grep -cxF "POST $path" "$tmp" || true)" ;;
      page)   printf "  page   %-46s %d\n" "$path" "$(awk -v p="$path" '$2 == p' "$tmp" | wc -l | tr -d ' ')" ;;
      ''|'#'*) ;;
      *) echo "  skipped line: $kind $path" >&2 ;;
    esac
  done < "$ENDPOINTS_FILE"
  rm -f "$tmp"
}

case "${1:-all}" in
  logs) logs "${2:-}" "${3:-}" ;;
  all) core ;;
  *) echo "usage: $0 [all | logs FROM TO]" >&2; exit 2 ;;
esac
