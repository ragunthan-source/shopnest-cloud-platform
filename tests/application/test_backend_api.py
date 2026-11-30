import unittest
import os
import sys
from pathlib import Path

# Set test environment
os.environ["DATABASE_URL"] = "sqlite:///:memory:"
os.environ["ENVIRONMENT"] = "test"

# Add backend directory to sys.path
backend_path = str(Path(__file__).resolve().parent.parent.parent / "application" / "backend")
if backend_path not in sys.path:
    sys.path.insert(0, backend_path)

try:
    from fastapi.testclient import TestClient
    from app.main import app
    from app.database import Base, engine
    FASTAPI_AVAILABLE = True
except ImportError:
    FASTAPI_AVAILABLE = False


class TestBackendEndpoints(unittest.TestCase):
    def setUp(self):
        if not FASTAPI_AVAILABLE:
            self.skipTest("FastAPI testclient not installed in host environment.")
        self.client = TestClient(app)

    def test_health_endpoint(self):
        if not FASTAPI_AVAILABLE:
            self.skipTest("FastAPI not installed.")
        response = self.client.get("/healthz")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["status"], "ok")


if __name__ == "__main__":
    unittest.main()
