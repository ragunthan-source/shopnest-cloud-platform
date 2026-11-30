import React, { useState } from 'react';

export default function Cart({
  isOpen,
  onClose,
  items,
  onUpdateQuantity,
  onRemoveItem,
  onCheckout,
  isCheckingOut
}) {
  const [customerEmail, setCustomerEmail] = useState('developer@shopnest.local');
  const [shippingAddress, setShippingAddress] = useState('742 Evergreen Terrace, Sector 4');

  if (!isOpen) return null;

  const subtotal = items.reduce(
    (sum, item) => sum + Number(item.product.price) * item.quantity,
    0
  );
  const estimatedTax = subtotal * 0.08;
  const grandTotal = subtotal + estimatedTax;

  const handleSubmit = (e) => {
    e.preventDefault();
    if (items.length === 0) return;
    onCheckout({
      customer_email: customerEmail,
      shipping_address: shippingAddress,
      items: items.map((i) => ({
        product_id: i.product.id,
        quantity: i.quantity,
      })),
    });
  };

  return (
    <div className="cart-backdrop" onClick={onClose}>
      <div className="cart-drawer" onClick={(e) => e.stopPropagation()}>
        <div className="cart-header">
          <h2>Shopping Cart ({items.length})</h2>
          <button className="cart-close-btn" onClick={onClose}>
            ✕
          </button>
        </div>

        <div className="cart-body">
          {items.length === 0 ? (
            <div className="empty-cart-state">
              <span className="empty-icon">🛒</span>
              <p>Your ShopNest cart is currently empty.</p>
              <button className="browse-btn" onClick={onClose}>
                Browse Products
              </button>
            </div>
          ) : (
            <div className="cart-items-list">
              {items.map(({ product, quantity }) => (
                <div key={product.id} className="cart-item">
                  <img
                    src={product.image_url || 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500&q=80'}
                    alt={product.name}
                    className="cart-item-img"
                  />
                  <div className="cart-item-info">
                    <h4>{product.name}</h4>
                    <div className="cart-item-price">
                      ${Number(product.price).toFixed(2)} each
                    </div>
                    <div className="cart-item-controls">
                      <button
                        onClick={() => onUpdateQuantity(product.id, quantity - 1)}
                        className="qty-btn"
                      >
                        -
                      </button>
                      <span className="qty-value">{quantity}</span>
                      <button
                        onClick={() => onUpdateQuantity(product.id, quantity + 1)}
                        disabled={quantity >= product.stock_quantity}
                        className="qty-btn"
                      >
                        +
                      </button>
                      <button
                        onClick={() => onRemoveItem(product.id)}
                        className="remove-btn"
                      >
                        Remove
                      </button>
                    </div>
                  </div>
                  <div className="cart-item-total">
                    ${(Number(product.price) * quantity).toFixed(2)}
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>

        {items.length > 0 && (
          <form className="cart-footer" onSubmit={handleSubmit}>
            <div className="checkout-inputs">
              <label>
                Customer Email:
                <input
                  type="email"
                  required
                  value={customerEmail}
                  onChange={(e) => setCustomerEmail(e.target.value)}
                />
              </label>
              <label>
                Shipping Address:
                <input
                  type="text"
                  required
                  value={shippingAddress}
                  onChange={(e) => setShippingAddress(e.target.value)}
                />
              </label>
            </div>

            <div className="price-summary">
              <div className="summary-row">
                <span>Subtotal</span>
                <span>${subtotal.toFixed(2)}</span>
              </div>
              <div className="summary-row">
                <span>Estimated Tax (8%)</span>
                <span>${estimatedTax.toFixed(2)}</span>
              </div>
              <div className="summary-row grand-total">
                <span>Total</span>
                <span>${grandTotal.toFixed(2)}</span>
              </div>
            </div>

            <button
              type="submit"
              className="checkout-btn"
              disabled={isCheckingOut}
            >
              {isCheckingOut ? 'Processing Order...' : `Place Order ($${grandTotal.toFixed(2)})`}
            </button>
          </form>
        )}
      </div>
    </div>
  );
}
