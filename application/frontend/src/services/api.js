const API_BASE_URL = process.env.REACT_APP_API_URL || '/api/v1';

export async function fetchHealth() {
  try {
    const res = await fetch('/healthz');
    if (!res.ok) throw new Error(`Health HTTP error: ${res.status}`);
    return await res.json();
  } catch (err) {
    return { status: 'unreachable', error: err.message };
  }
}

export async function fetchReadiness() {
  try {
    const res = await fetch('/readyz');
    const data = await res.json();
    return { ok: res.ok, ...data };
  } catch (err) {
    return { ok: false, status: 'disconnected', database_connected: false };
  }
}

export async function getProducts(category = '', search = '') {
  const params = new URLSearchParams();
  if (category && category !== 'All') params.append('category', category);
  if (search) params.append('search', search);

  const url = `${API_BASE_URL}/products?${params.toString()}`;
  const res = await fetch(url);
  if (!res.ok) {
    throw new Error(`Failed to fetch products: ${res.statusText}`);
  }
  return await res.json();
}

export async function getProductById(productId) {
  const res = await fetch(`${API_BASE_URL}/products/${productId}`);
  if (!res.ok) {
    throw new Error(`Product not found: ${res.statusText}`);
  }
  return await res.json();
}

export async function submitOrder(orderData) {
  const res = await fetch(`${API_BASE_URL}/orders`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(orderData),
  });

  if (!res.ok) {
    const errorDetails = await res.json().catch(() => ({}));
    throw new Error(errorDetails.detail || `Order failed with code ${res.status}`);
  }
  return await res.json();
}
