import unittest
import os
import sys
from pathlib import Path

# Add backend directory to sys.path
backend_path = str(Path(__file__).resolve().parent.parent.parent / "application" / "backend")
if backend_path not in sys.path:
    sys.path.insert(0, backend_path)

try:
    from app.schemas import ProductCreate, OrderCreate, OrderItemCreate
    SCHEMAS_AVAILABLE = True
except ImportError:
    SCHEMAS_AVAILABLE = False


class TestApplicationSchemas(unittest.TestCase):
    def test_schema_import(self):
        """Verify schemas can be imported when dependencies exist."""
        if not SCHEMAS_AVAILABLE:
            self.skipTest("FastAPI/Pydantic not installed in current interpreter environment.")

        # Test valid product model validation
        product = ProductCreate(
            name="Cloud Architect Desk Mat",
            price=29.99,
            stock_quantity=50,
            category="Accessories"
        )
        self.assertEqual(product.name, "Cloud Architect Desk Mat")
        self.assertEqual(product.price, 29.99)


if __name__ == "__main__":
    unittest.main()
