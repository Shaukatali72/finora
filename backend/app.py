"""Personal finance demo API. Stores monetary amounts as integer paise."""
import os
import sqlite3
from contextlib import closing
from datetime import date
from pathlib import Path
from typing import Literal

from fastapi import FastAPI
from backend import receipt
from pydantic import BaseModel, Field, StringConstraints
from typing_extensions import Annotated

Label = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=100)]


class TransactionCreate(BaseModel):
    kind: Literal["income", "expense"]
    amount_paise: Annotated[int, Field(strict=True, gt=0, le=100_000_000_000)]
    merchant: Label
    category: Label
    date: date


class Transaction(TransactionCreate):
    id: int


class Summary(BaseModel):
    income_paise: int
    expense_paise: int
    balance_paise: int


def create_app(db_path: Path | str) -> FastAPI:
    """Create an isolated app with a persistent SQLite store."""
    def connect():
        connection = sqlite3.connect(db_path)
        connection.row_factory = sqlite3.Row
        return connection

    with closing(connect()) as connection, connection:
        connection.execute("""
            CREATE TABLE IF NOT EXISTS transactions (
                id INTEGER PRIMARY KEY,
                kind TEXT NOT NULL CHECK(kind IN ('income', 'expense')),
                amount_paise INTEGER NOT NULL CHECK(amount_paise > 0),
                merchant TEXT NOT NULL,
                category TEXT NOT NULL,
                date TEXT NOT NULL
            )
        """)

    app = FastAPI(title="Finora API", version="0.1.0")

    @app.get("/health")
    def health():
        return {"status": "ok"}

    @app.get("/transactions", response_model=list[Transaction])
    def list_transactions():
        with closing(connect()) as connection:
            return [dict(row) for row in connection.execute(
                "SELECT * FROM transactions ORDER BY date DESC, id DESC"
            )]

    @app.post("/transactions", status_code=201, response_model=Transaction)
    def add_transaction(transaction: TransactionCreate):
        with closing(connect()) as connection, connection:
            cursor = connection.execute(
                "INSERT INTO transactions(kind, amount_paise, merchant, category, date) "
                "VALUES (?, ?, ?, ?, ?)",
                (transaction.kind, transaction.amount_paise, transaction.merchant,
                 transaction.category, transaction.date.isoformat()),
            )
            return Transaction(id=cursor.lastrowid, **transaction.model_dump())

    @app.get("/summary", response_model=Summary)
    def summary():
        with closing(connect()) as connection:
            totals = dict(connection.execute(
                "SELECT kind, SUM(amount_paise) FROM transactions GROUP BY kind"
            ).fetchall())
        income = totals.get("income", 0)
        expense = totals.get("expense", 0)
        return Summary(income_paise=income, expense_paise=expense,
                       balance_paise=income - expense)

    @app.post("/receipt/parse", response_model=receipt.ReceiptDraft)
    def parse_receipt(data: receipt.ReceiptInput):
        return receipt.extract(data)

    return app


def production_app() -> FastAPI:
    return create_app(Path(os.environ.get("FINORA_DB", "finora.sqlite")))
