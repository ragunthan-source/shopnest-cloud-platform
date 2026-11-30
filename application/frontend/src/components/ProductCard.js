import React from 'react';

export default function ProductCard({ product, onSelectProduct, onAddToCart }) {
  const isOutOfStock = product.stock_quantity <= 0;

  return (
    <div className="product-card">
      <div className="product-image-container" onClick={() => onSelectProduct(product)}>
        <img
          src={product.image_url || 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500&q=80'}
          alt={product.name}
          className="product-image"
          loading="lazy"
        />
        <span className="product-category-tag">{product.category}</span>
      </div>

      <div className="product-body">
        <h3 className="product-title" onClick={() => onSelectProduct(product)}>
          {product.name}
        </h3>
        <p className="product-description">{product.description}</p>

        <div className="product-footer">
          <div className="product-price-block">
            <span className="price-symbol">$</span>
            <span className="price-amount">{Number(product.price).toFixed(2)}</span>
            <span className={`stock-status ${isOutOfStock ? 'stock-out' : 'stock-available'}`}>
              {isOutOfStock ? 'Out of stock' : `${product.stock_quantity} in stock`}
            </span>
          </div>

          <button
            className="add-to-cart-btn"
            disabled={isOutOfStock}
            onClick={() => onAddToCart(product)}
          >
            {isOutOfStock ? 'Sold Out' : 'Add to Cart'}
          </button>
        </div>
      </div>
    </div>
  );
}
