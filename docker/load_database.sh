#!/bin/bash
# Runs once, when the database volume is created: builds the schema and loads the sample data.
set -e

for file in /project/sql/*.sql; do
  echo "Loading $file"
  sqlplus -s -L "$APP_USER/$APP_USER_PASSWORD@//localhost/XEPDB1" <<EOF
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET DEFINE OFF
SET FEEDBACK OFF
SET SQLBLANKLINES ON
@$file
EXIT
EOF
done
