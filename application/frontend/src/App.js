import React, { useState, useEffect, useCallback } from 'react';
import Navbar from './components/Navbar';
import ProductCard from './components/ProductCard';
import ProductDetail from './components/ProductDetail';
import Cart from './components/Cart';
import HealthStatus from './components/HealthStatus';
import { getProducts, submitOrder, fetchHealth, fetchReadiness } from './services/api';

const CATEGORIES = ['All', 'Electronics', 'Accessories', 'Furniture', 'Apparel'];

export default function App() {
  const [products, setProducts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [selectedCategory, setSelectedCategory] = useState('All');
  const [searchQuery, setSearchQuery] = useState('');
  const [cartItems, setCartItems] = useState([]);
  const [isCartOpen, setIsCartOpen] = useState(false);
  const [selectedProduct, setSelectedProduct] = useState(null);
  const [isCheckingOut, setIsCheckingOut] = useState(false);
  const [banner, setBanner] = useState(null);

  // Health state
  const [healthData, setHealthData] = useState(null);
  const [readinessData, setReadinessData] = useState(null);

  const checkPlatformHealth = useCallback(async () => {
    const [h, r] = await Promise.all([fetchHealth(), fetchReadiness()]);
    setHealthData(h);
    setReadinessData(r);
  }, []);

  const loadProducts = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const data = await getProducts(selectedCategory, searchQuery);
      setProducts(data);
    } catch (err) {
      setError(err.message || 'Failed to retrieve products from backend API.');
    } finally {
      setLoading(false);
    }
  }, [selectedCategory, searchQuery]);

  useEffect(() => {
    checkPlatformHealth();
    const interval = setInterval(checkPlatformHealth, 15000);
    return () => clearInterval(interval);
  }, [checkPlatformHealth]);

  useEffect(() => {
    const timer = setTimeout(() => {
      loadProducts();
    }, 200);
    return () => clearTimeout(timer);
  }, [loadProducts]);

  const handleAddToCart = (product, qty = 1) => {
    setCartItems((prev) => {
      const existing = prev.find((i) => i.product.id === product.id);
      if (existing) {
        return prev.map((i) =>
          i.product.id === product.id
            ? { ...i, quantity: Math.min(product.stock_quantity, i.quantity + qty) }
            : i
        );
      }
      return [...prev, { product, quantity: qty }];
    });
    showBanner(`Added "${product.name}" to your cart.`, 'success');
  };

  const handleUpdateQuantity = (productId, newQty) => {
    if (newQty <= 0) {
      handleRemoveItem(productId);
      return;
    }
    setCartItems((prev) =>
      prev.map((i) => (i.product.id === productId ? { ...i, quantity: newQty } : i))
    );
  };

  const handleRemoveItem = (productId) => {
    setCartItems((prev) => prev.filter((i) => i.product.id !== productId));
  };

  const handleCheckout = async (orderPayload) => {
    try {
      setIsCheckingOut(true);
      const createdOrder = await submitOrder(orderPayload);
      setCartItems([]);
      setIsCartOpen(false);
      showBanner(
        `Order ${createdOrder.id.slice(0, 8)} confirmed! Total: $${createdOrder.total_amount}.`,
        'success'
      );
      // Reload products to refresh stock counts
      loadProducts();
    } catch (err) {
      showBanner(`Checkout failed: ${err.message}`, 'error');
    } finally {
      setIsCheckingOut(false);
    }
  };

  const showBanner = (message, type = 'info') => {
    setBanner({ message, type });
    setTimeout(() => setBanner(null), 5000);
  };

  const totalCartCount = cartItems.reduce((acc, item) => acc + item.quantity, 0);

  const systemStatus = {
    state: readinessData?.database_connected ? 'healthy' : 'degraded',
    label: readinessData?.database_connected ? 'Systems Operational' : 'Degraded Connectivity',
  };

  return (
    <div className="app-container">
      <Navbar
        categories={CATEGORIES}
        selectedCategory={selectedCategory}
        onSelectCategory={setSelectedCategory}
        searchQuery={searchQuery}
        onSearchChange={setSearchQuery}
        cartCount={totalCartCount}
        onOpenCart={() => setIsCartOpen(true)}
        systemStatus={systemStatus}
      />

      {banner && (
        <div className={`notification-banner banner-${banner.type}`}>
          <span>{banner.message}</span>
          <button onClick={() => setBanner(null)}>✕</button>
        </div>
      )}

      <main className="main-content">
        <HealthStatus
          healthData={healthData}
          readinessData={readinessData}
          onRefresh={checkPlatformHealth}
        />

        <section className="catalog-section">
          <div className="section-header">
            <h2>Product Catalog {selectedCategory !== 'All' ? `(${selectedCategory})` : ''}</h2>
            <span className="results-count">
              {loading ? 'Searching...' : `${products.length} products found`}
            </span>
          </div>

          {loading ? (
            <div className="loading-state">
              <div className="spinner"></div>
              <p>Fetching active catalog from FastAPI backend...</p>
            </div>
          ) : error ? (
            <div className="error-card">
              <h3>Unable to Connect to Backend Service</h3>
              <p>{error}</p>
              <button className="retry-btn" onClick={loadProducts}>
                Retry Request
              </button>
            </div>
          ) : products.length === 0 ? (
            <div className="no-products-state">
              <p>No products match your current filters.</p>
            </div>
          ) : (
            <div className="product-grid">
              {products.map((prod) => (
                <ProductCard
                  key={prod.id}
                  product={prod}
                  onSelectProduct={setSelectedProduct}
                  onAddToCart={handleAddToCart}
                />
              ))}
            </div>
          )}
        </section>
      </main>

      {selectedProduct && (
        <ProductDetail
          product={selectedProduct}
          onClose={() => setSelectedProduct(null)}
          onAddToCart={handleAddToCart}
        />
      )}

      <Cart
        isOpen={isCartOpen}
        onClose={() => setIsCartOpen(false)}
        items={cartItems}
        onUpdateQuantity={handleUpdateQuantity}
        onRemoveItem={handleRemoveItem}
        onCheckout={handleCheckout}
        isCheckingOut={isCheckingOut}
      />

      <footer className="footer">
        <p>ShopNest Cloud Platform &copy; 2026 &bull; Architected on AWS EKS &bull; Terraform &bull; Prometheus &bull; GitHub Actions</p>
      </footer>
    </div>
  );
}
