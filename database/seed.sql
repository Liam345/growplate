-- GrowPlate Database Seed Data
-- Sample data for testing and development

-- ===================================
-- SAMPLE TENANTS (Restaurants)
-- ===================================

INSERT INTO tenants (id, name, domain, subdomain, email, phone, address, settings) VALUES 
(
    '123e4567-e89b-12d3-a456-426614174001',
    'Pizza Palace',
    'pizzapalace.com',
    'pizzapalace',
    'owner@pizzapalace.com',
    '+1-555-0123',
    '{"street": "123 Main St", "city": "New York", "state": "NY", "zip": "10001", "country": "US"}',
    '{"timezone": "America/New_York", "currency": "USD", "theme": {"primaryColor": "#e53e3e"}}'
),
(
    '123e4567-e89b-12d3-a456-426614174002',
    'Burger Spot',
    'burgerspot.com',
    'burgerspot',
    'owner@burgerspot.com',
    '+1-555-0124',
    '{"street": "456 Oak Ave", "city": "Los Angeles", "state": "CA", "zip": "90210", "country": "US"}',
    '{"timezone": "America/Los_Angeles", "currency": "USD", "theme": {"primaryColor": "#38a169"}}'
),
(
    '123e4567-e89b-12d3-a456-426614174003',
    'Sushi Zen',
    'sushizen.com',
    'sushizen',
    'owner@sushizen.com',
    '+1-555-0125',
    '{"street": "789 Pine St", "city": "San Francisco", "state": "CA", "zip": "94102", "country": "US"}',
    '{"timezone": "America/Los_Angeles", "currency": "USD", "theme": {"primaryColor": "#3182ce"}}'
);

-- ===================================
-- FEATURE FLAGS
-- ===================================

-- Pizza Palace: All features enabled
INSERT INTO tenant_features (tenant_id, feature_name, enabled) VALUES 
('123e4567-e89b-12d3-a456-426614174001', 'menu', TRUE),
('123e4567-e89b-12d3-a456-426614174001', 'orders', TRUE),
('123e4567-e89b-12d3-a456-426614174001', 'loyalty', TRUE);

-- Burger Spot: Menu and orders only
INSERT INTO tenant_features (tenant_id, feature_name, enabled) VALUES 
('123e4567-e89b-12d3-a456-426614174002', 'menu', TRUE),
('123e4567-e89b-12d3-a456-426614174002', 'orders', TRUE),
('123e4567-e89b-12d3-a456-426614174002', 'loyalty', FALSE);

-- Sushi Zen: Menu only
INSERT INTO tenant_features (tenant_id, feature_name, enabled) VALUES 
('123e4567-e89b-12d3-a456-426614174003', 'menu', TRUE),
('123e4567-e89b-12d3-a456-426614174003', 'orders', FALSE),
('123e4567-e89b-12d3-a456-426614174003', 'loyalty', FALSE);

-- ===================================
-- SAMPLE USERS
-- ===================================

-- Pizza Palace Users
INSERT INTO users (id, tenant_id, email, password_hash, first_name, last_name, role, phone, loyalty_points) VALUES 
-- Owner
('223e4567-e89b-12d3-a456-426614174001', '123e4567-e89b-12d3-a456-426614174001', 'owner@pizzapalace.com', '$2a$10$CwTycUXWue0Thq9StjUM0uJ8/8/1.9Uz6P/0.Fx/J.BN5x5N5O5Bu', 'Tony', 'Soprano', 'owner', '+1-555-0123', 0),
-- Staff
('223e4567-e89b-12d3-a456-426614174011', '123e4567-e89b-12d3-a456-426614174001', 'manager@pizzapalace.com', '$2a$10$CwTycUXWue0Thq9StjUM0uJ8/8/1.9Uz6P/0.Fx/J.BN5x5N5O5Bu', 'Maria', 'Garcia', 'staff', '+1-555-0133', 0),
-- Customers
('223e4567-e89b-12d3-a456-426614174021', '123e4567-e89b-12d3-a456-426614174001', 'john@customer.com', '$2a$10$CwTycUXWue0Thq9StjUM0uJ8/8/1.9Uz6P/0.Fx/J.BN5x5N5O5Bu', 'John', 'Doe', 'customer', '+1-555-0143', 250),
('223e4567-e89b-12d3-a456-426614174022', '123e4567-e89b-12d3-a456-426614174001', 'jane@customer.com', '$2a$10$CwTycUXWue0Thq9StjUM0uJ8/8/1.9Uz6P/0.Fx/J.BN5x5N5O5Bu', 'Jane', 'Smith', 'customer', '+1-555-0153', 480);

-- Burger Spot Users
INSERT INTO users (id, tenant_id, email, password_hash, first_name, last_name, role, phone, loyalty_points) VALUES 
-- Owner
('223e4567-e89b-12d3-a456-426614174002', '123e4567-e89b-12d3-a456-426614174002', 'owner@burgerspot.com', '$2a$10$CwTycUXWue0Thq9StjUM0uJ8/8/1.9Uz6P/0.Fx/J.BN5x5N5O5Bu', 'Bob', 'Wilson', 'owner', '+1-555-0124', 0),
-- Customer
('223e4567-e89b-12d3-a456-426614174023', '123e4567-e89b-12d3-a456-426614174002', 'mike@customer.com', '$2a$10$CwTycUXWue0Thq9StjUM0uJ8/8/1.9Uz6P/0.Fx/J.BN5x5N5O5Bu', 'Mike', 'Johnson', 'customer', '+1-555-0163', 0);

-- Sushi Zen Users  
INSERT INTO users (id, tenant_id, email, password_hash, first_name, last_name, role, phone, loyalty_points) VALUES 
-- Owner
('223e4567-e89b-12d3-a456-426614174003', '123e4567-e89b-12d3-a456-426614174003', 'owner@sushizen.com', '$2a$10$CwTycUXWue0Thq9StjUM0uJ8/8/1.9Uz6P/0.Fx/J.BN5x5N5O5Bu', 'Kenji', 'Tanaka', 'owner', '+1-555-0125', 0);

-- ===================================
-- SAMPLE MENU DATA
-- ===================================

-- Pizza Palace Menu
INSERT INTO menu_categories (id, tenant_id, name, description, sort_order) VALUES 
('323e4567-e89b-12d3-a456-426614174001', '123e4567-e89b-12d3-a456-426614174001', 'Appetizers', 'Start your meal right', 1),
('323e4567-e89b-12d3-a456-426614174002', '123e4567-e89b-12d3-a456-426614174001', 'Pizzas', 'Our signature wood-fired pizzas', 2),
('323e4567-e89b-12d3-a456-426614174003', '123e4567-e89b-12d3-a456-426614174001', 'Beverages', 'Refreshing drinks', 3);

INSERT INTO menu_items (id, tenant_id, category_id, name, description, price, allergens, dietary_tags, prep_time_minutes, sort_order) VALUES 
-- Appetizers
('423e4567-e89b-12d3-a456-426614174001', '123e4567-e89b-12d3-a456-426614174001', '323e4567-e89b-12d3-a456-426614174001', 'Garlic Bread', 'Fresh baked bread with garlic butter and herbs', 8.99, '{"gluten", "dairy"}', '{"vegetarian"}', 10, 1),
('423e4567-e89b-12d3-a456-426614174002', '123e4567-e89b-12d3-a456-426614174001', '323e4567-e89b-12d3-a456-426614174001', 'Caesar Salad', 'Crisp romaine, parmesan, croutons, caesar dressing', 12.99, '{"dairy", "eggs"}', '{"vegetarian"}', 5, 2),
-- Pizzas
('423e4567-e89b-12d3-a456-426614174003', '123e4567-e89b-12d3-a456-426614174001', '323e4567-e89b-12d3-a456-426614174002', 'Margherita', 'Fresh mozzarella, tomato sauce, basil', 18.99, '{"gluten", "dairy"}', '{"vegetarian"}', 15, 1),
('423e4567-e89b-12d3-a456-426614174004', '123e4567-e89b-12d3-a456-426614174001', '323e4567-e89b-12d3-a456-426614174002', 'Pepperoni', 'Classic pepperoni with mozzarella cheese', 21.99, '{"gluten", "dairy"}', '{}', 15, 2),
('423e4567-e89b-12d3-a456-426614174005', '123e4567-e89b-12d3-a456-426614174001', '323e4567-e89b-12d3-a456-426614174002', 'Supreme', 'Pepperoni, sausage, peppers, onions, mushrooms', 26.99, '{"gluten", "dairy"}', '{}', 18, 3),
-- Beverages
('423e4567-e89b-12d3-a456-426614174006', '123e4567-e89b-12d3-a456-426614174001', '323e4567-e89b-12d3-a456-426614174003', 'Coca Cola', 'Classic Coke', 2.99, '{}', '{"vegan"}', 1, 1),
('423e4567-e89b-12d3-a456-426614174007', '123e4567-e89b-12d3-a456-426614174001', '323e4567-e89b-12d3-a456-426614174003', 'Italian Soda', 'Sparkling water with fruit syrup', 3.99, '{}', '{"vegan"}', 2, 2);

-- Burger Spot Menu
INSERT INTO menu_categories (id, tenant_id, name, description, sort_order) VALUES 
('323e4567-e89b-12d3-a456-426614174011', '123e4567-e89b-12d3-a456-426614174002', 'Burgers', 'Juicy beef burgers', 1),
('323e4567-e89b-12d3-a456-426614174012', '123e4567-e89b-12d3-a456-426614174002', 'Sides', 'Perfect accompaniments', 2),
('323e4567-e89b-12d3-a456-426614174013', '123e4567-e89b-12d3-a456-426614174002', 'Shakes', 'Thick milkshakes', 3);

INSERT INTO menu_items (id, tenant_id, category_id, name, description, price, allergens, dietary_tags, prep_time_minutes, sort_order) VALUES 
-- Burgers
('423e4567-e89b-12d3-a456-426614174011', '123e4567-e89b-12d3-a456-426614174002', '323e4567-e89b-12d3-a456-426614174011', 'Classic Burger', 'Beef patty, lettuce, tomato, onion, pickle', 14.99, '{"gluten", "dairy"}', '{}', 12, 1),
('423e4567-e89b-12d3-a456-426614174012', '123e4567-e89b-12d3-a456-426614174002', '323e4567-e89b-12d3-a456-426614174011', 'Cheeseburger', 'Classic burger with American cheese', 16.99, '{"gluten", "dairy"}', '{}', 12, 2),
('423e4567-e89b-12d3-a456-426614174013', '123e4567-e89b-12d3-a456-426614174002', '323e4567-e89b-12d3-a456-426614174011', 'Veggie Burger', 'Plant-based patty with all the fixings', 15.99, '{"gluten"}', '{"vegetarian", "vegan"}', 12, 3),
-- Sides
('423e4567-e89b-12d3-a456-426614174014', '123e4567-e89b-12d3-a456-426614174002', '323e4567-e89b-12d3-a456-426614174012', 'French Fries', 'Crispy golden fries', 5.99, '{}', '{"vegan"}', 8, 1),
('423e4567-e89b-12d3-a456-426614174015', '123e4567-e89b-12d3-a456-426614174002', '323e4567-e89b-12d3-a456-426614174012', 'Onion Rings', 'Beer-battered onion rings', 7.99, '{"gluten"}', '{"vegetarian"}', 10, 2),
-- Shakes
('423e4567-e89b-12d3-a456-426614174016', '123e4567-e89b-12d3-a456-426614174002', '323e4567-e89b-12d3-a456-426614174013', 'Vanilla Shake', 'Classic vanilla milkshake', 6.99, '{"dairy"}', '{"vegetarian"}', 3, 1),
('423e4567-e89b-12d3-a456-426614174017', '123e4567-e89b-12d3-a456-426614174002', '323e4567-e89b-12d3-a456-426614174013', 'Chocolate Shake', 'Rich chocolate milkshake', 6.99, '{"dairy"}', '{"vegetarian"}', 3, 2);

-- Sushi Zen Menu (Menu only, no orders)
INSERT INTO menu_categories (id, tenant_id, name, description, sort_order) VALUES 
('323e4567-e89b-12d3-a456-426614174021', '123e4567-e89b-12d3-a456-426614174003', 'Nigiri', 'Fresh fish over seasoned rice', 1),
('323e4567-e89b-12d3-a456-426614174022', '123e4567-e89b-12d3-a456-426614174003', 'Rolls', 'Traditional and specialty rolls', 2),
('323e4567-e89b-12d3-a456-426614174023', '123e4567-e89b-12d3-a456-426614174003', 'Appetizers', 'Start your sushi experience', 3);

INSERT INTO menu_items (id, tenant_id, category_id, name, description, price, allergens, dietary_tags, prep_time_minutes, sort_order) VALUES 
-- Nigiri
('423e4567-e89b-12d3-a456-426614174021', '123e4567-e89b-12d3-a456-426614174003', '323e4567-e89b-12d3-a456-426614174021', 'Salmon Nigiri', 'Fresh Atlantic salmon', 6.99, '{"fish"}', '{"gluten_free"}', 5, 1),
('423e4567-e89b-12d3-a456-426614174022', '123e4567-e89b-12d3-a456-426614174003', '323e4567-e89b-12d3-a456-426614174021', 'Tuna Nigiri', 'Premium bluefin tuna', 8.99, '{"fish"}', '{"gluten_free"}', 5, 2),
-- Rolls
('423e4567-e89b-12d3-a456-426614174023', '123e4567-e89b-12d3-a456-426614174003', '323e4567-e89b-12d3-a456-426614174022', 'California Roll', 'Crab, avocado, cucumber', 12.99, '{"shellfish"}', '{"gluten_free"}', 8, 1),
('423e4567-e89b-12d3-a456-426614174024', '123e4567-e89b-12d3-a456-426614174003', '323e4567-e89b-12d3-a456-426614174022', 'Dragon Roll', 'Eel, cucumber, avocado on top', 18.99, '{"fish"}', '{"gluten_free"}', 12, 2),
-- Appetizers
('423e4567-e89b-12d3-a456-426614174025', '123e4567-e89b-12d3-a456-426614174003', '323e4567-e89b-12d3-a456-426614174023', 'Edamame', 'Steamed and salted soybeans', 5.99, '{"soy"}', '{"vegan", "gluten_free"}', 3, 1),
('423e4567-e89b-12d3-a456-426614174026', '123e4567-e89b-12d3-a456-426614174003', '323e4567-e89b-12d3-a456-426614174023', 'Miso Soup', 'Traditional soybean soup', 4.99, '{"soy"}', '{"vegan", "gluten_free"}', 5, 2);

-- ===================================
-- SAMPLE ORDERS (Pizza Palace only)
-- ===================================

INSERT INTO orders (id, tenant_id, customer_id, order_number, status, order_type, subtotal, tax_amount, total_amount, payment_status, customer_notes) VALUES 
('523e4567-e89b-12d3-a456-426614174001', '123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174021', 'PIZZ-20241218-001', 'completed', 'takeout', 30.98, 2.48, 33.46, 'paid', 'Extra crispy please'),
('523e4567-e89b-12d3-a456-426614174002', '123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174022', 'PIZZ-20241218-002', 'preparing', 'delivery', 21.99, 1.76, 23.75, 'paid', 'Apartment 4B'),
('523e4567-e89b-12d3-a456-426614174003', '123e4567-e89b-12d3-a456-426614174001', NULL, 'PIZZ-20241218-003', 'confirmed', 'takeout', 45.97, 3.68, 49.65, 'paid', NULL);

-- Set guest customer info for order 3
UPDATE orders SET 
  customer_name = 'Michael Brown',
  customer_email = 'michael@guest.com',
  customer_phone = '+1-555-0999'
WHERE id = '523e4567-e89b-12d3-a456-426614174003';

INSERT INTO order_items (order_id, menu_item_id, quantity, unit_price, total_price, special_instructions) VALUES 
-- Order 1: John's order
('523e4567-e89b-12d3-a456-426614174001', '423e4567-e89b-12d3-a456-426614174001', 1, 8.99, 8.99, NULL),
('523e4567-e89b-12d3-a456-426614174001', '423e4567-e89b-12d3-a456-426614174004', 1, 21.99, 21.99, 'Extra crispy'),
-- Order 2: Jane's order
('523e4567-e89b-12d3-a456-426614174002', '423e4567-e89b-12d3-a456-426614174003', 1, 18.99, 18.99, NULL),
('523e4567-e89b-12d3-a456-426614174002', '423e4567-e89b-12d3-a456-426614174006', 1, 2.99, 2.99, NULL),
-- Order 3: Michael's order (guest)
('523e4567-e89b-12d3-a456-426614174003', '423e4567-e89b-12d3-a456-426614174003', 1, 18.99, 18.99, NULL),
('523e4567-e89b-12d3-a456-426614174003', '423e4567-e89b-12d3-a456-426614174005', 1, 26.99, 26.99, 'No mushrooms');

-- ===================================
-- SAMPLE LOYALTY DATA (Pizza Palace only)
-- ===================================

-- Loyalty Rewards
INSERT INTO loyalty_rewards (id, tenant_id, name, description, points_required, reward_type, reward_value) VALUES 
('623e4567-e89b-12d3-a456-426614174001', '123e4567-e89b-12d3-a456-426614174001', 'Free Garlic Bread', 'Complimentary garlic bread', 100, 'free_item', NULL),
('623e4567-e89b-12d3-a456-426614174002', '123e4567-e89b-12d3-a456-426614174001', '$5 Off Order', 'Five dollars off your order', 200, 'discount_amount', 5.00),
('623e4567-e89b-12d3-a456-426614174003', '123e4567-e89b-12d3-a456-426614174001', '10% Off Order', 'Ten percent off your order', 500, 'discount_percent', 10.00);

-- Loyalty Transactions
INSERT INTO loyalty_transactions (tenant_id, customer_id, order_id, transaction_type, points, description) VALUES 
-- John's transactions
('123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174021', '523e4567-e89b-12d3-a456-426614174001', 'earned', 33, 'Points earned from order PIZZ-20241218-001'),
('123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174021', NULL, 'earned', 50, 'Welcome bonus'),
('123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174021', NULL, 'earned', 167, 'Previous orders points'),
-- Jane's transactions  
('123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174022', '523e4567-e89b-12d3-a456-426614174002', 'earned', 24, 'Points earned from order PIZZ-20241218-002'),
('123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174022', NULL, 'earned', 50, 'Welcome bonus'),
('123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174022', NULL, 'earned', 456, 'Previous orders points'),
('123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174022', NULL, 'redeemed', -50, 'Redeemed free garlic bread');

-- Sample redemption
INSERT INTO loyalty_redemptions (tenant_id, customer_id, reward_id, points_used, discount_applied) VALUES 
('123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174022', '623e4567-e89b-12d3-a456-426614174001', 50, 8.99);

-- ===================================
-- SAMPLE AUDIT LOGS
-- ===================================

INSERT INTO audit_logs (tenant_id, user_id, action, entity_type, entity_id, new_values) VALUES 
('123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174001', 'CREATE', 'menu_item', '423e4567-e89b-12d3-a456-426614174003', '{"name": "Margherita", "price": 18.99}'),
('123e4567-e89b-12d3-a456-426614174001', '223e4567-e89b-12d3-a456-426614174021', 'CREATE', 'order', '523e4567-e89b-12d3-a456-426614174001', '{"order_number": "PIZZ-20241218-001", "total_amount": 33.46}'),
('123e4567-e89b-12d3-a456-426614174002', '223e4567-e89b-12d3-a456-426614174002', 'CREATE', 'menu_item', '423e4567-e89b-12d3-a456-426614174011', '{"name": "Classic Burger", "price": 14.99}');

-- ===================================
-- UPDATE STATISTICS
-- ===================================

-- Update search vectors for existing menu items
UPDATE menu_items SET search_vector = 
    setweight(to_tsvector('english', COALESCE(name, '')), 'A') ||
    setweight(to_tsvector('english', COALESCE(description, '')), 'B') ||
    setweight(to_tsvector('english', array_to_string(COALESCE(dietary_tags, '{}'), ' ')), 'C');

-- Refresh materialized views if any exist
-- Note: We're using regular views in this schema, so no refresh needed

-- Update table statistics
ANALYZE tenants;
ANALYZE users;
ANALYZE tenant_features;
ANALYZE menu_categories;
ANALYZE menu_items;
ANALYZE orders;
ANALYZE order_items;
ANALYZE loyalty_transactions;
ANALYZE loyalty_rewards;