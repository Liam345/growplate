// Authentication and authorization types

export interface JWTPayload {
  userId: string;
  tenantId: string;
  role: 'owner' | 'staff' | 'customer';
  email: string;
  iat?: number;
  exp?: number;
}

export interface LoginRequest {
  email: string;
  password: string;
  tenantDomain?: string;
}

export interface LoginResponse {
  success: boolean;
  token?: string;
  user?: {
    id: string;
    email: string;
    role: string;
    first_name?: string;
    last_name?: string;
  };
  tenant?: {
    id: string;
    name: string;
    domain: string;
  };
  error?: string;
}

export interface RegisterRequest {
  email: string;
  password: string;
  first_name?: string;
  last_name?: string;
  role?: 'owner' | 'staff' | 'customer';
  tenant_id?: string;
}

export interface AuthUser {
  id: string;
  email: string;
  role: 'owner' | 'staff' | 'customer';
  first_name?: string;
  last_name?: string;
  tenant_id: string;
}
