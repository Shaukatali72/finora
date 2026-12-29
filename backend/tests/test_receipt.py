import base64
import json
from fastapi.testclient import TestClient
from backend.app import create_app
from backend import receipt


class FakeResponse:
    def __enter__(self):
        return self
    def __exit__(self, *_):
        return False
    def read(self):
        return json.dumps({"choices": [{"message": {"content": json.dumps({"merchant": "Sample Cafe", "amount_paise": 62000, "category": "Food"})}}]}).encode()


def test_receipt_is_draft_only(tmp_path, monkeypatch):
    monkeypatch.setenv("OPENAI_API_KEY", "fake-test-key")
    monkeypatch.setenv("OPENAI_MODEL", "fake-test-model")
    monkeypatch.setattr(receipt, "urlopen", lambda *args, **kwargs: FakeResponse())
    client = TestClient(create_app(tmp_path / "db.sqlite"))
    data = {"image_base64": base64.b64encode(b"\xff\xd8\xffsample").decode(), "mime_type": "image/jpeg"}
    result = client.post("/receipt/parse", json=data)
    assert result.status_code == 200
    assert result.json()["amount_paise"] == 62000
    assert client.get("/transactions").json() == []


def test_receipt_rejects_invalid_image(tmp_path):
    client = TestClient(create_app(tmp_path / "db.sqlite"))
    assert client.post("/receipt/parse", json={"image_base64": "aaaa", "mime_type": "image/jpeg"}).status_code == 422
