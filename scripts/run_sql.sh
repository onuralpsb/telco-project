#!/bin/bash
# Run a SQL file from this project inside the Oracle container.
# Usage: ./scripts/run_sql.sh queries/telco_analysis.sql
set -euo pipefail
cd "$(dirname "$0")/.."
file=${1:?Usage: ./scripts/run_sql.sh path/to/file.sql}

docker compose exec -T oracledb bash -c 'sqlplus -s -L "$APP_USER/$APP_USER_PASSWORD@//localhost/XEPDB1"' <<EOF
WHENEVER OSERROR EXIT FAILURE
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET DEFINE OFF
SET SQLBLANKLINES ON
SET LINESIZE 160
SET PAGESIZE 100
COLUMN NAME FORMAT A24
COLUMN TARIFF_NAME FORMAT A20
COLUMN CITY FORMAT A16
@/project/$file
EXIT
EOF
