#!/bin/sh
# Crea los usuarios y bases de datos la primera vez que arranca PostgreSQL.
set -e
crear() {
  psql -v ON_ERROR_STOP=1 -U postgres -v usuario="$1" -v clave="$2" -v base="$3" <<'SQL'
CREATE USER :"usuario" WITH PASSWORD :'clave';
CREATE DATABASE :"base" OWNER :"usuario";
SQL
}
crear farmcalendar "$FC_DB_PASSWORD" farm_calendar
crear gatekeeper "$GK_DB_PASSWORD" gatekeeper
crear reporting "$RP_DB_PASSWORD" reporting
