#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

IFS= read -r -s -p "Choose a password for CUST901: " demo_password </dev/tty
printf '\n'
if [[ -z "$demo_password" ]]; then
    printf '%s\n' 'Enter a non-empty password.' >&2
    exit 1
fi

printf '%s\n' "$demo_password" | docker compose exec -T postgres sh -ec '
    IFS= read -r DEMO_PASSWORD
    export DEMO_PASSWORD
    exec psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /setup_customer.sql
'
printf '%s\n' 'CUST901 setup complete. If the account already existed, its password was preserved.'
