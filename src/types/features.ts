// Feature flag types

export type FeatureName = 'orders' | 'loyalty' | 'menu';

export type Features = Record<FeatureName, boolean>;

export interface FeatureFlag {
  id: string;
  tenant_id: string;
  feature_name: FeatureName;
  enabled: boolean;
  created_at: Date;
  updated_at: Date;
}

export interface FeatureConfig {
  name: FeatureName;
  displayName: string;
  description: string;
  defaultEnabled: boolean;
  dependencies?: FeatureName[];
}

export const AVAILABLE_FEATURES: FeatureConfig[] = [
  {
    name: 'menu',
    displayName: 'Menu Management',
    description: 'Create and manage restaurant menus, categories, and items',
    defaultEnabled: true,
  },
  {
    name: 'orders',
    displayName: 'Order Management',
    description: 'Process customer orders and manage order workflow',
    defaultEnabled: true,
    dependencies: ['menu'],
  },
  {
    name: 'loyalty',
    displayName: 'Loyalty Program',
    description: 'Customer loyalty points and rewards system',
    defaultEnabled: false,
    dependencies: ['orders'],
  },
];
