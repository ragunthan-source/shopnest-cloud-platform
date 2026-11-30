import React from 'react';

export default function Navbar({
  categories,
  selectedCategory,
  onSelectCategory,
  searchQuery,
  onSearchChange,
  cartCount,
  onOpenCart,
  systemStatus
}) {
  return (
    <header className="navbar">
      <div className="navbar-top">
        <div className="brand">
          <div className="brand-logo">🛍️</div>
          <div>
            <h1 className="brand-title">ShopNest</h1>
            <span className="brand-tagline">Cloud-Native E-Commerce</span>
          </div>
        </div>

        <div className="search-bar">
          <input
            type="text"
            placeholder="Search products, gear, hardware..."
            value={searchQuery}
            onChange={(e) => onSearchChange(e.target.value)}
          />
        </div>

        <div className="navbar-actions">
          <div className={`status-pill status-${systemStatus.state}`}>
            <span className="status-dot"></span>
            <span className="status-label">{systemStatus.label}</span>
          </div>

          <button className="cart-button" onClick={onOpenCart} aria-label="Open Shopping Cart">
            <span className="cart-icon">🛒</span>
            <span className="cart-text">Cart</span>
            {cartCount > 0 && <span className="cart-badge">{cartCount}</span>}
          </button>
        </div>
      </div>

      <nav className="category-nav">
        {categories.map((cat) => (
          <button
            key={cat}
            className={`category-chip ${selectedCategory === cat ? 'active' : ''}`}
            onClick={() => onSelectCategory(cat)}
          >
            {cat}
          </button>
        ))}
      </nav>
    </header>
  );
}
