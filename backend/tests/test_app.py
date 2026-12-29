from datetime import date

from fastapi.testclient import TestClient

from backend.app import create_app


def test_transaction_persists_and_summary_uses_integer_paise(tmp_path):
    db = tmp_path / "finora.sqlite"
    client = TestClient(create_app(db))
    assert client.get("/transactions").json() == []
    for kind, amount in [("income", 100_005), ("expense", 22_999)]:
        response = client.post("/transactions", json={
            "kind": kind, "amount_paise": amount, "merchant": "Example",
            "category": "General", "date": "2026-12-29",
        })
        assert response.status_code == 201
    restarted = TestClient(create_app(db))
    assert len(restarted.get("/transactions").json()) == 2
    assert restarted.get("/summary").json() == {
        "income_paise": 100_005, "expense_paise": 22_999, "balance_paise": 77_006
    }


def test_invalid_transaction_is_rejected(tmp_path):
    client = TestClient(create_app(tmp_path / "finora.sqlite"))
    valid = {"kind": "expense", "amount_paise": 100, "merchant": "Cafe",
             "category": "Food", "date": date.today().isoformat()}
    for change in [{"amount_paise": 0}, {"amount_paise": -10}, {"amount_paise": 1.5},
                   {"kind": "unknown"}, {"merchant": ""}, {"date": "not-a-date"}]:
        assert client.post("/transactions", json=valid | change).status_code == 422
    assert client.get("/transactions").json() == []
