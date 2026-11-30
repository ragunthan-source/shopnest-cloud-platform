from typing import List, Optional
from datetime import datetime
from pydantic import BaseModel, EmailStr, Field


# Health & Probes
class HealthResponse(BaseModel):
    status: str = "ok"
    version: str
    environment: str
    timestamp: datetime


class ReadinessResponse(BaseModel):
    status: str
    database_connected: bool
    details: Optional[str] = None


# Product Schemas
class ProductBase(BaseModel):
    name: str = Field(..., min_length=2, max_length=255)
    description: Optional[str] = None
    price: float = Field(..., gt=0)
    stock_quantity: int = Field(..., ge=0)
    category: str = Field(..., min_length=2, max_length=100)
    image_url: Optional[str] = None
    is_active: bool = True


class ProductCreate(ProductBase):
    pass


class ProductResponse(ProductBase):
    id: str
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


# Order Schemas
class OrderItemCreate(BaseModel):
    product_id: str
    quantity: int = Field(..., gt=0)


class OrderItemResponse(BaseModel):
    id: str
    product_id: str
    quantity: int
    unit_price: float

    class Config:
        from_attributes = True


class OrderCreate(BaseModel):
    customer_email: EmailStr
    shipping_address: str = Field(..., min_length=5)
    items: List[OrderItemCreate] = Field(..., min_items=1)


class OrderResponse(BaseModel):
    id: str
    customer_email: str
    total_amount: float
    status: str
    shipping_address: str
    created_at: datetime
    items: List[OrderItemResponse]

    class Config:
        from_attributes = True
