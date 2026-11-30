import React, { useState } from 'react';

export default function ProductDetail({ product, onClose, onAddToCart }) {
  const [quantity, setQuantity] = useState(1);

  if (!product) return null;

  const handleAdd = () => {
    onAddToCart(product, quantity);
    onClose();
  };

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal-content" onClick={(e) => e.stopPropagation()}>
        <button className="modal-close-btn" onClick={onClose} aria-label="Close Modal">
          ✕
        </button>

        <div className="product-detail-layout">
          <div className="detail-image-box">
            <img
              src={product.image_url || 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500&q=80'}
              alt={product.name}
            />
          </div>

          <div className="detail-info-box">
            <span className="detail-category">{product.category}</span>
            <h2 className="detail-title">{product.name}</h2>
            <div className="detail-price">${Number(product.price).toFixed(2)}</div>
            <p className="detail-description">{product.description}</p>

            <div className="detail-metadata">
              <div>
                <strong>Product ID:</strong> <code>{product.id}</code>
              </div>
              <div>
                <strong>Availability:</strong>{' '}
                <span className={product.stock_quantity > 0 ? 'text-success' : 'text-danger'}>
                  {product.stock_quantity > 0 ? `${product.stock_quantity} units available` : 'Out of stock'}
                </span>
              </div>
            </div>

            <div className="detail-actions">
              <div className="quantity-selector">
                <button
                  onClick={() => setQuantity((q) => Math.max(1, q - 1))}
                  disabled={quantity <= 1}
                >
                  -
                </button>
                <span>{quantity}</span>
                <button
                  onClick={() => setQuantity((q) => Math.min(product.stock_quantity, q + 1))}
                  disabled={quantity >= product.stock_quantity}
                >
                  +
                </button>
              </div>

              <button
                className="add-to-cart-btn large"
                disabled={product.stock_quantity <= 0}
                onClick={handleAdd}
              >
                Add {quantity} to Cart (${(Number(product.price) * quantity).toFixed(2)})
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
