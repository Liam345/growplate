-- GrowPlate Database Indexes
-- Performance optimization indexes for multi-tenant queries

-- ===================================
-- PRIMARY PERFORMANCE INDEXES
-- ===================================

-- Tenants
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_tenants_domain ON tenants(domain);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_tenants_subdomain ON tenants(subdomain) WHERE subdomain IS NOT NULL;

-- Users
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_users_tenant_id ON users(tenant_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_users_tenant_email ON users(tenant_id, email);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_users_tenant_role ON users(tenant_id, role);

-- Feature Flags
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_tenant_features_tenant_id ON tenant_features(tenant_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_tenant_features_enabled ON tenant_features(tenant_id, enabled) WHERE enabled = TRUE;

-- Menu Categories
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_categories_tenant_id ON menu_categories(tenant_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_categories_active ON menu_categories(tenant_id, is_active) WHERE is_active = TRUE;
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_categories_sort ON menu_categories(tenant_id, sort_order);

-- Menu Items
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_tenant_id ON menu_items(tenant_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_category ON menu_items(category_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_tenant_category ON menu_items(tenant_id, category_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_available ON menu_items(tenant_id, is_available) WHERE is_available = TRUE;
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_sort ON menu_items(tenant_id, category_id, sort_order);

-- Full-text search index for menu items
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_search ON menu_items USING gin(search_vector);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_name_trgm ON menu_items USING gin(name gin_trgm_ops);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_description_trgm ON menu_items USING gin(description gin_trgm_ops);

-- Dietary and allergen filters
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_dietary_tags ON menu_items USING gin(dietary_tags);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_allergens ON menu_items USING gin(allergens);

-- ===================================
-- ORDER MANAGEMENT INDEXES
-- ===================================

-- Orders
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_tenant_id ON orders(tenant_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_tenant_customer ON orders(tenant_id, customer_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_status ON orders(tenant_id, status);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_payment_status ON orders(payment_status);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_created_at ON orders(created_at);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_tenant_created ON orders(tenant_id, created_at DESC);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_order_number ON orders(tenant_id, order_number);

-- Orders by status for kitchen display
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_active_status ON orders(tenant_id, status, created_at) 
WHERE status IN ('confirmed', 'preparing', 'ready');

-- Orders by date for analytics
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_date ON orders(tenant_id, DATE(created_at));
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_completed_date ON orders(tenant_id, DATE(created_at)) 
WHERE status = 'completed';

-- Order Items
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_order_items_menu_item ON order_items(menu_item_id);

-- Order Status History
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_order_status_history_order_id ON order_status_history(order_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_order_status_history_created ON order_status_history(created_at);

-- ===================================
-- LOYALTY SYSTEM INDEXES
-- ===================================

-- Loyalty Transactions
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_transactions_tenant_id ON loyalty_transactions(tenant_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_transactions_customer ON loyalty_transactions(customer_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_transactions_tenant_customer ON loyalty_transactions(tenant_id, customer_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_transactions_order ON loyalty_transactions(order_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_transactions_type ON loyalty_transactions(transaction_type);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_transactions_created ON loyalty_transactions(created_at);

-- Active points (not expired)
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_transactions_active ON loyalty_transactions(tenant_id, customer_id, points) 
WHERE expires_at IS NULL OR expires_at > NOW();

-- Loyalty Rewards
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_rewards_tenant_id ON loyalty_rewards(tenant_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_rewards_active ON loyalty_rewards(tenant_id, is_active) WHERE is_active = TRUE;
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_rewards_points ON loyalty_rewards(points_required);

-- Loyalty Redemptions
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_redemptions_tenant_id ON loyalty_redemptions(tenant_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_redemptions_customer ON loyalty_redemptions(customer_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_redemptions_reward ON loyalty_redemptions(reward_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_redemptions_order ON loyalty_redemptions(order_id);

-- ===================================
-- AUDIT AND SESSION INDEXES
-- ===================================

-- Audit Logs
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_audit_logs_tenant_id ON audit_logs(tenant_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_audit_logs_created ON audit_logs(created_at);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_audit_logs_action ON audit_logs(action);

-- User Sessions
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_user_sessions_user_id ON user_sessions(user_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_user_sessions_token_hash ON user_sessions(token_hash);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_user_sessions_expires ON user_sessions(expires_at);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_user_sessions_active ON user_sessions(user_id, is_active) WHERE is_active = TRUE;

-- ===================================
-- COMPOSITE INDEXES FOR COMMON QUERIES
-- ===================================

-- Dashboard queries
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_dashboard ON orders(tenant_id, status, created_at DESC) 
WHERE status IN ('pending', 'confirmed', 'preparing', 'ready');

-- Menu display queries
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_display ON menu_items(tenant_id, category_id, is_available, sort_order) 
WHERE is_available = TRUE;

-- Customer order history
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_customer_orders ON orders(customer_id, created_at DESC);

-- Revenue analytics
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_revenue ON orders(tenant_id, payment_status, DATE(created_at), total_amount) 
WHERE payment_status = 'paid';

-- Popular items analytics
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_order_items_analytics ON order_items(menu_item_id, quantity);

-- ===================================
-- PARTIAL INDEXES FOR EFFICIENCY
-- ===================================

-- Only index active users
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_users_active ON users(tenant_id, role, email) WHERE is_active = TRUE;

-- Only index available menu items
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_menu_items_available_search ON menu_items USING gin(search_vector) 
WHERE is_available = TRUE;

-- Only index pending/processing orders
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_processing ON orders(tenant_id, created_at) 
WHERE status IN ('pending', 'confirmed', 'preparing');

-- Only index valid loyalty rewards
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_rewards_valid ON loyalty_rewards(tenant_id, points_required) 
WHERE is_active = TRUE AND (valid_until IS NULL OR valid_until > NOW());

-- ===================================
-- MAINTENANCE INDEXES
-- ===================================

-- For cleanup operations
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_user_sessions_cleanup ON user_sessions(expires_at) WHERE expires_at < NOW();
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_loyalty_transactions_expired ON loyalty_transactions(expires_at) WHERE expires_at < NOW();

-- ===================================
-- STATISTICS AND MAINTENANCE
-- ===================================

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
ANALYZE loyalty_redemptions;
ANALYZE audit_logs;
ANALYZE user_sessions;