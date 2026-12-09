from src.invoices import unpaid_invoices


def test_unpaid_invoices_empty_for_unknown_customer():
    assert unpaid_invoices(-1) == []
