// Database entity types (will be expanded in database tasks)

export interface Tenant {
  id: string;
  name: string;
  domain: string;
  subdomain?: string;
  email: string;
  phone?: string;
  address?: Record<string, any>;
  settings: Record<string, any>;
  stripe_account_id?: string;
  created_at: Date;
  updated_at: Date;
}

export interface User {
  id: string;
  tenant_id: string;
  email: string;
  first_name?: string;
  last_name?: string;
  role: 'owner' | 'staff' | 'customer';
  phone?: string;
  loyalty_points: number;
  created_at: Date;
  updated_at: Date;
}

// Placeholder types for other entities
export interface MenuCategory {
  id: string;
  tenant_id: string;
  name: string;
  description?: string;
  sort_order: number;
  is_active: boolean;
  created_at: Date;
}

export interface MenuItem {
  id: string;
  tenant_id: string;
  category_id?: string;
  name: string;
  description?: string;
  price: number;
  image_url?: string;
  is_available: boolean;
  sort_order: number;
  created_at: Date;
  updated_at: Date;
}

export interface Order {
  id: string;
  tenant_id: string;
  customer_id?: string;
  order_number: string;
  status:
    | 'pending'
    | 'confirmed'
    | 'preparing'
    | 'ready'
    | 'completed'
    | 'cancelled';
  order_type: 'dine_in' | 'takeout' | 'delivery';
  subtotal: number;
  tax_amount: number;
  tip_amount: number;
  total_amount: number;
  payment_status: 'pending' | 'paid' | 'failed' | 'refunded';
  stripe_payment_intent_id?: string;
  customer_notes?: string;
  estimated_ready_time?: Date;
  created_at: Date;
  updated_at: Date;
}
