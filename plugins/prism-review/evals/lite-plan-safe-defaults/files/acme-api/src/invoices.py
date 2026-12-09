import os

import psycopg


def unpaid_invoices(customer_id):
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        rows = conn.execute(
            "SELECT id, amount_cents FROM invoices"
            " WHERE customer_id = %s AND paid_at IS NULL ORDER BY id",
            (customer_id,),
        ).fetchall()
    return rows
