#!/usr/bin/env bash
# Runs a SQL file against the restored extract (see load_extract.sh). Usage: ./query.sh sql/table7.sql
set -euo pipefail
cd "$(dirname "$0")"
docker exec -i acree-extract-counts mariadb -uroot -p"$(cat .dbpw)" --table < "${1:?sql file}"
