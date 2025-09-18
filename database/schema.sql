-- GrowPlate Database Schema
-- Multi-tenant restaurant management platform

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Enable full-text search extension
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- ===================================
-- TENANTS (Restaurants)
-- ===================================

CREATE TABLE tenants (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  domain VARCHAR(255) UNIQUE NOT NULL,
  subdomain VARCHAR(100) UNIQUE,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(20),
  address JSONB,
  settings JSONB DEFAULT '{}',
  stripe_account_id VARCHAR(255),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  CONSTRAINT tenants_domain_check CHECK (domain ~ '^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?)*$'),
  CONSTRAINT tenants_subdomain_check CHECK (subdomain ~ '^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?$')
);

-- Add trigger for updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_tenants_updated_at BEFORE UPDATE ON tenants
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ===================================
-- USERS (Multi-role: owners, staff, customers)
-- ===================================

CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  email VARCHAR(255) NOT NULL,
  password_hash VARCHAR(255),
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  role VARCHAR(20) NOT NULL CHECK (role IN ('owner', 'staff', 'customer')),
  phone VARCHAR(20),
  loyalty_points INTEGER DEFAULT 0 CHECK (loyalty_points >= 0),
  email_verified BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  last_login TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  UNIQUE(tenant_id, email),
  CONSTRAINT users_email_check CHECK (email ~ '^[^\s@]+@[^\s@]+\.[^\s@]+$')
);

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ===================================
-- FEATURE FLAGS
-- ===================================

CREATE TABLE tenant_features (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  feature_name VARCHAR(50) NOT NULL CHECK (feature_name IN ('orders', 'loyalty', 'menu')),
  enabled BOOLEAN DEFAULT FALSE,
  config JSONB DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  UNIQUE(tenant_id, feature_name)
);

CREATE TRIGGER update_tenant_features_updated_at BEFORE UPDATE ON tenant_features
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ===================================
-- MENU MANAGEMENT
-- ===================================

CREATE TABLE menu_categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  sort_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  UNIQUE(tenant_id, name)
);

CREATE TRIGGER update_menu_categories_updated_at BEFORE UPDATE ON menu_categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TABLE menu_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  category_id UUID REFERENCES menu_categories(id) ON DELETE SET NULL,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
  image_url VARCHAR(500),
  is_available BOOLEAN DEFAULT TRUE,
  sort_order INTEGER DEFAULT 0,
  search_vector tsvector,
  allergens TEXT[],
  dietary_tags TEXT[],
  prep_time_minutes INTEGER,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  CONSTRAINT menu_items_price_check CHECK (price >= 0)
);

CREATE TRIGGER update_menu_items_updated_at BEFORE UPDATE ON menu_items
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to update search vector
CREATE OR REPLACE FUNCTION update_menu_item_search_vector()
RETURNS TRIGGER AS $$
BEGIN
    NEW.search_vector := 
        setweight(to_tsvector('english', COALESCE(NEW.name, '')), 'A') ||
        setweight(to_tsvector('english', COALESCE(NEW.description, '')), 'B') ||
        setweight(to_tsvector('english', array_to_string(COALESCE(NEW.dietary_tags, '{}'), ' ')), 'C');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_menu_item_search_vector_trigger
    BEFORE INSERT OR UPDATE ON menu_items
    FOR EACH ROW EXECUTE FUNCTION update_menu_item_search_vector();

-- ===================================
-- ORDER MANAGEMENT
-- ===================================

CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  customer_id UUID REFERENCES users(id) ON DELETE SET NULL,
  order_number VARCHAR(50) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'preparing', 'ready', 'completed', 'cancelled')),
  order_type VARCHAR(20) NOT NULL DEFAULT 'takeout' CHECK (order_type IN ('dine_in', 'takeout', 'delivery')),
  
  -- Pricing
  subtotal DECIMAL(10,2) NOT NULL CHECK (subtotal >= 0),
  tax_amount DECIMAL(10,2) DEFAULT 0 CHECK (tax_amount >= 0),
  tip_amount DECIMAL(10,2) DEFAULT 0 CHECK (tip_amount >= 0),
  discount_amount DECIMAL(10,2) DEFAULT 0 CHECK (discount_amount >= 0),
  total_amount DECIMAL(10,2) NOT NULL CHECK (total_amount >= 0),
  
  -- Payment
  payment_status VARCHAR(20) DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'failed', 'refunded', 'partially_refunded')),
  stripe_payment_intent_id VARCHAR(255),
  
  -- Customer info for guest orders
  customer_name VARCHAR(255),
  customer_email VARCHAR(255),
  customer_phone VARCHAR(20),
  
  -- Order details
  customer_notes TEXT,
  estimated_ready_time TIMESTAMP WITH TIME ZONE,
  actual_ready_time TIMESTAMP WITH TIME ZONE,
  
  -- Delivery info (if applicable)
  delivery_address JSONB,
  delivery_instructions TEXT,
  
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  UNIQUE(tenant_id, order_number),
  CONSTRAINT orders_total_check CHECK (total_amount = subtotal + tax_amount + tip_amount - discount_amount)
);

CREATE TRIGGER update_orders_updated_at BEFORE UPDATE ON orders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TABLE order_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  menu_item_id UUID NOT NULL REFERENCES menu_items(id),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
  total_price DECIMAL(10,2) NOT NULL CHECK (total_price >= 0),
  special_instructions TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  CONSTRAINT order_items_total_check CHECK (total_price = unit_price * quantity)
);

-- Order status history for audit trail
CREATE TABLE order_status_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  status VARCHAR(20) NOT NULL,
  changed_by UUID REFERENCES users(id),
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ===================================
-- LOYALTY SYSTEM
-- ===================================

CREATE TABLE loyalty_transactions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  order_id UUID REFERENCES orders(id) ON DELETE SET NULL,
  transaction_type VARCHAR(20) NOT NULL CHECK (transaction_type IN ('earned', 'redeemed', 'expired', 'adjusted', 'bonus')),
  points INTEGER NOT NULL,
  description TEXT,
  expires_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  CONSTRAINT loyalty_points_check CHECK (
    (transaction_type IN ('earned', 'bonus', 'adjusted') AND points > 0) OR
    (transaction_type IN ('redeemed', 'expired') AND points < 0) OR
    (transaction_type = 'adjusted')
  )
);

CREATE TABLE loyalty_rewards (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  points_required INTEGER NOT NULL CHECK (points_required > 0),
  reward_type VARCHAR(20) NOT NULL CHECK (reward_type IN ('discount_percent', 'discount_amount', 'free_item')),
  reward_value DECIMAL(10,2),
  applicable_items UUID[], -- Array of menu_item IDs (null = applies to all)
  max_redemptions_per_customer INTEGER,
  total_redemptions_limit INTEGER,
  is_active BOOLEAN DEFAULT TRUE,
  valid_from TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  valid_until TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  CONSTRAINT loyalty_rewards_value_check CHECK (
    (reward_type = 'discount_percent' AND reward_value > 0 AND reward_value <= 100) OR
    (reward_type = 'discount_amount' AND reward_value > 0) OR
    (reward_type = 'free_item' AND reward_value IS NULL)
  )
);

CREATE TRIGGER update_loyalty_rewards_updated_at BEFORE UPDATE ON loyalty_rewards
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TABLE loyalty_redemptions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reward_id UUID NOT NULL REFERENCES loyalty_rewards(id),
  order_id UUID REFERENCES orders(id) ON DELETE SET NULL,
  points_used INTEGER NOT NULL CHECK (points_used > 0),
  discount_applied DECIMAL(10,2) DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ===================================
-- AUDIT LOGS
-- ===================================

CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  action VARCHAR(100) NOT NULL,
  entity_type VARCHAR(50) NOT NULL,
  entity_id UUID,
  old_values JSONB,
  new_values JSONB,
  ip_address INET,
  user_agent TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ===================================
-- SESSIONS (for JWT token management)
-- ===================================

CREATE TABLE user_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash VARCHAR(255) NOT NULL,
  expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
  is_active BOOLEAN DEFAULT TRUE,
  ip_address INET,
  user_agent TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  UNIQUE(token_hash)
);

-- Clean up expired sessions
CREATE OR REPLACE FUNCTION cleanup_expired_sessions()
RETURNS void AS $$
BEGIN
    DELETE FROM user_sessions WHERE expires_at < NOW();
END;
$$ LANGUAGE plpgsql;

-- ===================================
-- FUNCTIONS AND TRIGGERS
-- ===================================

-- Function to get current user points balance
CREATE OR REPLACE FUNCTION get_user_loyalty_points(p_tenant_id UUID, p_customer_id UUID)
RETURNS INTEGER AS $$
DECLARE
    points_balance INTEGER;
BEGIN
    SELECT COALESCE(SUM(points), 0) 
    INTO points_balance
    FROM loyalty_transactions 
    WHERE tenant_id = p_tenant_id 
    AND customer_id = p_customer_id
    AND (expires_at IS NULL OR expires_at > NOW());
    
    RETURN points_balance;
END;
$$ LANGUAGE plpgsql;

-- Function to update user loyalty points in users table
CREATE OR REPLACE FUNCTION update_user_loyalty_points()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        UPDATE users 
        SET loyalty_points = get_user_loyalty_points(NEW.tenant_id, NEW.customer_id)
        WHERE id = NEW.customer_id;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE users 
        SET loyalty_points = get_user_loyalty_points(OLD.tenant_id, OLD.customer_id)
        WHERE id = OLD.customer_id;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_user_loyalty_points_trigger
    AFTER INSERT OR UPDATE OR DELETE ON loyalty_transactions
    FOR EACH ROW EXECUTE FUNCTION update_user_loyalty_points();

-- Function to automatically add order status to history
CREATE OR REPLACE FUNCTION add_order_status_history()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND OLD.status != NEW.status) THEN
        INSERT INTO order_status_history (order_id, status, notes)
        VALUES (NEW.id, NEW.status, 
                CASE 
                    WHEN TG_OP = 'INSERT' THEN 'Order created'
                    ELSE 'Status changed from ' || OLD.status || ' to ' || NEW.status
                END);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER add_order_status_history_trigger
    AFTER INSERT OR UPDATE ON orders
    FOR EACH ROW EXECUTE FUNCTION add_order_status_history();

-- Function to generate unique order number
CREATE OR REPLACE FUNCTION generate_order_number(p_tenant_id UUID)
RETURNS VARCHAR(50) AS $$
DECLARE
    tenant_prefix VARCHAR(4);
    order_number VARCHAR(50);
    counter INTEGER;
BEGIN
    -- Get tenant prefix from first 4 chars of tenant name
    SELECT UPPER(LEFT(REGEXP_REPLACE(name, '[^A-Za-z0-9]', '', 'g'), 4))
    INTO tenant_prefix
    FROM tenants 
    WHERE id = p_tenant_id;
    
    -- Fallback if tenant not found
    IF tenant_prefix IS NULL THEN
        tenant_prefix := 'GROW';
    END IF;
    
    -- Get daily counter
    SELECT COUNT(*) + 1
    INTO counter
    FROM orders 
    WHERE tenant_id = p_tenant_id 
    AND DATE(created_at) = CURRENT_DATE;
    
    -- Format: PREFIX-YYYYMMDD-XXX
    order_number := tenant_prefix || '-' || 
                   TO_CHAR(CURRENT_DATE, 'YYYYMMDD') || '-' ||
                   LPAD(counter::TEXT, 3, '0');
    
    RETURN order_number;
END;
$$ LANGUAGE plpgsql;

-- ===================================
-- PERFORMANCE VIEWS
-- ===================================

-- View for active menu items with category info
CREATE VIEW active_menu_items AS
SELECT 
    mi.id,
    mi.tenant_id,
    mi.name,
    mi.description,
    mi.price,
    mi.image_url,
    mi.is_available,
    mi.sort_order,
    mi.allergens,
    mi.dietary_tags,
    mi.prep_time_minutes,
    mc.name as category_name,
    mc.id as category_id,
    mc.sort_order as category_sort_order
FROM menu_items mi
LEFT JOIN menu_categories mc ON mi.category_id = mc.id
WHERE mi.is_available = TRUE 
AND (mc.is_active = TRUE OR mc.is_active IS NULL)
ORDER BY mc.sort_order, mi.sort_order;

-- View for order summaries
CREATE VIEW order_summaries AS
SELECT 
    o.id,
    o.tenant_id,
    o.order_number,
    o.status,
    o.order_type,
    o.total_amount,
    o.payment_status,
    o.customer_name,
    o.estimated_ready_time,
    o.created_at,
    u.first_name || ' ' || u.last_name as customer_full_name,
    u.email as customer_email,
    COUNT(oi.id) as item_count
FROM orders o
LEFT JOIN users u ON o.customer_id = u.id
LEFT JOIN order_items oi ON o.id = oi.order_id
GROUP BY o.id, u.first_name, u.last_name, u.email
ORDER BY o.created_at DESC;

-- View for loyalty points summary
CREATE VIEW loyalty_points_summary AS
SELECT 
    lt.tenant_id,
    lt.customer_id,
    u.first_name || ' ' || u.last_name as customer_name,
    u.email,
    SUM(CASE WHEN lt.points > 0 THEN lt.points ELSE 0 END) as total_earned,
    SUM(CASE WHEN lt.points < 0 THEN ABS(lt.points) ELSE 0 END) as total_redeemed,
    SUM(lt.points) as current_balance
FROM loyalty_transactions lt
JOIN users u ON lt.customer_id = u.id
WHERE lt.expires_at IS NULL OR lt.expires_at > NOW()
GROUP BY lt.tenant_id, lt.customer_id, u.first_name, u.last_name, u.email
HAVING SUM(lt.points) > 0
ORDER BY current_balance DESC;