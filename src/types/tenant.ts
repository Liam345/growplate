// Tenant-related types

export interface TenantContext {
  id: string;
  name: string;
  domain: string;
  subdomain?: string;
  settings: Record<string, any>;
  features: string[];
}

export interface TenantSettings {
  timezone?: string;
  currency?: string;
  theme?: {
    primaryColor?: string;
    logo?: string;
  };
  notifications?: {
    email?: boolean;
    sms?: boolean;
  };
}

export interface TenantFeatureConfig {
  tenant_id: string;
  feature_name: string;
  enabled: boolean;
  config?: Record<string, any>;
}
