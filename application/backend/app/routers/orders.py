from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from app.database import get_db
from app.models import Product, Order, OrderItem
from app.schemas import OrderCreate, OrderResponse
from app.utils.logging import logger

router = APIRouter(prefix="/orders", tags=["Orders"])


@router.post("", response_model=OrderResponse, status_code=status.HTTP_201_CREATED, summary="Create a new checkout order")
def create_order(order_in: OrderCreate, db: Session = Depends(get_db)):
    if not order_in.items:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Order must contain at least one item")

    total_amount = 0.0
    order_items_to_create = []

    # Transactional stock verification and price calculation
    for item in order_in.items:
        product = db.query(Product).filter(Product.id == item.product_id, Product.is_active == True).first()
        if not product:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Product {item.product_id} does not exist"
            )
        if product.stock_quantity < item.quantity:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Insufficient inventory for '{product.name}'. Requested: {item.quantity}, Available: {product.stock_quantity}"
            )

        item_total = float(product.price) * item.quantity
        total_amount += item_total

        # Decrement stock
        product.stock_quantity -= item.quantity

        order_items_to_create.append(
            OrderItem(
                product_id=product.id,
                quantity=item.quantity,
                unit_price=product.price
            )
        )

    new_order = Order(
        customer_email=order_in.customer_email,
        shipping_address=order_in.shipping_address,
        total_amount=round(total_amount, 2),
        status="CONFIRMED",
        items=order_items_to_create
    )

    db.add(new_order)
    db.commit()
    db.refresh(new_order)

    logger.info(f"Successfully processed order {new_order.id} for {new_order.customer_email} - Total: ${new_order.total_amount}")
    return new_order


@router.get("/{order_id}", response_model=OrderResponse, summary="Get order details by ID")
def get_order(order_id: str, db: Session = Depends(get_db)):
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Order not found")
    return order


@router.get("", response_model=List[OrderResponse], summary="List orders by customer email")
def list_orders(
    customer_email: Optional[str] = Query(None, description="Filter orders by customer email"),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db)
):
    query = db.query(Order)
    if customer_email:
        query = query.filter(Order.customer_email == customer_email)
    return query.order_by(Order.created_at.desc()).limit(limit).all()
