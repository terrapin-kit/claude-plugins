#!/usr/bin/env bash
set -eu
cp -R "$(dirname "$0")/files/." .
g() { git -c user.name=eval -c user.email=eval@example.com "$@"; }
cd acme-api
git init -q -b main
g add -A
g commit -q -m "Initial commit"
git clone -q --bare . ../acme-api-origin.git
git remote add origin ../acme-api-origin.git
git fetch -q origin
git remote set-head origin main
git switch -q -c add-overdue-total
cat >> src/invoices.py <<'PY'


def overdue_total_dollars(customer_id, today):
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        rows = conn.execute(
            "SELECT amount_cents FROM invoices"
            " WHERE customer_id = %s AND paid_at IS NULL AND due_date < %s",
            (customer_id, today),
        ).fetchall()
    return sum(r[0] for r in rows) / 100
PY
g commit -q -am "Add overdue total for a customer"
