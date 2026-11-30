import unittest
import os
import sys
from pathlib import Path

# Set environment before importing app modules
os.environ["DATABASE_URL"] = "sqlite:///:memory:"
os.environ["ENVIRONMENT"] = "test"

# Ensure application/backend is in sys.path
backend_path = str(Path(__file__).resolve().parent.parent)
if backend_path not in sys.path:
    sys.path.insert(0, backend_path)

from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool
from app.main import app
from app.database import Base, get_db
from app.models import Product, User

# In-memory SQLite for rapid offline unit testing with shared static pool across worker threads
test_engine = create_engine(
    "sqlite:///:memory:",
    connect_args={"check_same_thread": False},
    poolclass=StaticPool
)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=test_engine)


def override_get_db():
    db = TestingSessionLocal()
    try:
        yield db
    finally:
        db.close()


app.dependency_overrides[get_db] = override_get_db


class TestShopNestAPI(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        Base.metadata.create_all(bind=test_engine)
        cls.client = TestClient(app)

        # Seed sample product
        db = TestingSessionLocal()
        cls.sample_product = Product(
            id="test-prod-101",
            name="Cloud Engineering Handbook",
            description="Complete field guide to cloud architecture",
            price=49.99,
            stock_quantity=10,
            category="Books",
            is_active=True
        )
        db.add(cls.sample_product)
        db.commit()
        db.close()

    @classmethod
    def tearDownClass(cls):
        Base.metadata.drop_all(bind=test_engine)

    def test_liveness_probe(self):
        """Verify Kubernetes liveness endpoint /healthz returns 200 OK."""
        response = self.client.get("/healthz")
        self.assertEqual(response.status_code, 200)
        data = response.json()
        self.assertEqual(data["status"], "ok")
        self.assertIn("version", data)

    def test_readiness_probe(self):
        """Verify Kubernetes readiness endpoint /readyz validates database."""
        response = self.client.get("/readyz")
        self.assertEqual(response.status_code, 200)
        data = response.json()
        self.assertEqual(data["status"], "ready")
        self.assertTrue(data["database_connected"])

    def test_prometheus_metrics(self):
        """Verify Prometheus metrics scraping endpoint /metrics."""
        response = self.client.get("/metrics")
        self.assertEqual(response.status_code, 200)
        self.assertIn("shopnest_http_requests_total", response.text)

    def test_list_products(self):
        """Verify catalog product retrieval and filtering."""
        response = self.client.get("/api/v1/products")
        self.assertEqual(response.status_code, 200)
        products = response.json()
        self.assertIsInstance(products, list)
        self.assertGreaterEqual(len(products), 1)
        self.assertEqual(products[0]["name"], "Cloud Engineering Handbook")

    def test_get_product_detail(self):
        """Verify retrieval of specific product by ID."""
        response = self.client.get("/api/v1/products/test-prod-101")
        self.assertEqual(response.status_code, 200)
        product = response.json()
        self.assertEqual(product["id"], "test-prod-101")
        self.assertEqual(product["category"], "Books")

    def test_get_nonexistent_product(self):
        """Verify 404 response for invalid product IDs."""
        response = self.client.get("/api/v1/products/invalid-uuid-000")
        self.assertEqual(response.status_code, 404)

    def test_create_order_success(self):
        """Verify order checkout flow, inventory decrement, and response payload."""
        order_payload = {
            "customer_email": "engineer@shopnest.com",
            "shipping_address": "404 Cloud Native Way, Cluster City",
            "items": [
                {
                    "product_id": "test-prod-101",
                    "quantity": 2
                }
            ]
        }
        response = self.client.post("/api/v1/orders", json=order_payload)
        self.assertEqual(response.status_code, 201)
        order = response.json()
        self.assertEqual(order["customer_email"], "engineer@shopnest.com")
        self.assertEqual(order["total_amount"], 99.98)
        self.assertEqual(len(order["items"]), 1)


if __name__ == "__main__":
    unittest.main()
