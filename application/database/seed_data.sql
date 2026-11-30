-- Sample Seed Data for ShopNest E-Commerce Platform

-- Insert Default Demo Users
INSERT INTO users (id, email, full_name, hashed_password, is_active)
VALUES 
    ('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'demo.user@shopnest.local', 'DevOps Demo User', '$2b$12$eXampleHashedPasswordForDevOpsTestPurposesOnly', TRUE),
    ('b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'platform.admin@shopnest.local', 'Platform Administrator', '$2b$12$eXampleHashedPasswordAdminForTestingPurposes', TRUE)
ON CONFLICT (email) DO NOTHING;

-- Insert Realistic Product Catalog
INSERT INTO products (id, name, description, price, stock_quantity, category, image_url, is_active)
VALUES
    ('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a01', 'CloudPro Wireless ANC Headphones', 'Premium active noise-cancelling over-ear headphones with 40-hour battery life and multi-device Bluetooth pairing.', 199.99, 45, 'Electronics', 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500&q=80', TRUE),
    ('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a02', 'DevOps Ergonomic Mechanical Keyboard', 'Compact 75% hot-swappable mechanical keyboard featuring tactile brown switches and programmable RGB backlighting.', 129.50, 30, 'Electronics', 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=500&q=80', TRUE),
    ('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a03', 'Ultra-Wide 4K IPS Developer Monitor', '32-inch 4K UHD color-accurate IPS display with USB-C 90W power delivery, HDR600, and integrated KVM switch.', 549.00, 15, 'Electronics', 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?w=500&q=80', TRUE),
    ('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a04', 'Zero-Gravity Mesh Ergonomic Chair', 'Breathable lumbar-supporting office chair engineered for extended software engineering and cloud deployment sessions.', 349.99, 20, 'Furniture', 'https://images.unsplash.com/photo-1580481077111-9a7f340809b4?w=500&q=80', TRUE),
    ('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a05', 'ShopNest Heavyweight Organic Cotton Hoodie', '100% organic French terry cotton hoodie featuring embroidered minimalist cloud infrastructure badge.', 74.99, 60, 'Apparel', 'https://images.unsplash.com/photo-1556905055-8f358a7a47b2?w=500&q=80', TRUE),
    ('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a06', 'Thermal Double-Walled Travel Tumbler', '24oz vacuum-insulated stainless steel coffee mug keeping beverages hot for 12 hours during on-call rotations.', 28.50, 100, 'Accessories', 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=500&q=80', TRUE),
    ('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a07', 'Precision USB-C Thunderbolt 4 Docking Station', 'Dual 4K display output, 2.5Gbps Ethernet, SD UHS-II card reader, and 100W laptop host charging.', 189.00, 25, 'Electronics', 'https://images.unsplash.com/photo-1616440347437-b1c73416efc2?w=500&q=80', TRUE),
    ('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a08', 'Waterproof Laptop Commuter Backpack', 'Weather-resistant Cordura backpack with dedicated padded sleeve for 16-inch workstation laptops and tech organizers.', 89.95, 40, 'Accessories', 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=500&q=80', TRUE)
ON CONFLICT (id) DO NOTHING;
