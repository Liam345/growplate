# GrowPlate Database

This directory contains the PostgreSQL database schema, indexes, seed data, and setup scripts for the GrowPlate multi-tenant restaurant management platform.

## Files Overview

- **`schema.sql`** - Complete database schema with tables, triggers, functions, and views
- **`indexes.sql`** - Performance optimization indexes for multi-tenant queries
- **`seed.sql`** - Sample data for development and testing
- **`setup.sh`** - Automated database setup script
- **`migrations/`** - Database migration files (future)

## Quick Setup

### Prerequisites

- PostgreSQL 14+ installed and running
- `psql` command-line tool available
- Appropriate database permissions

### Basic Setup

```bash
# Navigate to database directory
cd database

# Run setup script
./setup.sh

# Or with sample data
./setup.sh --with-seed
```

### Manual Setup

If you prefer manual setup:

```bash
# Create database
createdb growplate

# Run schema
psql -d growplate -f schema.sql

# Create indexes
psql -d growplate -f indexes.sql

# Add sample data (optional)
psql -d growplate -f seed.sql
```

## Database Schema Overview

### Multi-Tenancy Design

The database uses a **shared database with tenant isolation** approach:

- Every table includes a `tenant_id` column
- Row-level security enforced through application code
- Domain-based tenant resolution
- Efficient resource utilization for 10,000+ restaurants

### Core Tables

#### Tenants
- Restaurant information and settings
- Domain and subdomain configuration
- Stripe account integration

#### Users
- Multi-role users (owner, staff, customer)
- Tenant-scoped authentication
- Loyalty points tracking

#### Feature Flags
- Per-tenant feature enable/disable
- Runtime configuration without deployment

#### Menu Management
- Categories and items with full-text search
- Allergen and dietary tag support
- Price and availability management

#### Order Management
- Complete order lifecycle tracking
- Payment integration with Stripe
- Order status history and audit trail

#### Loyalty System
- Points transactions and rewards
- Configurable reward types
- Redemption tracking

### Key Features

#### Full-Text Search
- PostgreSQL `tsvector` for menu item search
- Trigram indexes for fuzzy matching
- Multi-language support ready

#### Performance Optimization
- Comprehensive indexing strategy
- Partial indexes for efficiency
- Query-optimized views

#### Audit Trail
- Complete action logging
- User and system event tracking
- Change history preservation

#### Data Integrity
- Foreign key constraints
- Check constraints for business rules
- Trigger-based data validation

## Environment Configuration

Create a `.env.local` file with your database credentials:

```env
DATABASE_URL=postgresql://username:password@localhost:5432/growplate
REDIS_URL=redis://localhost:6379
```

## Sample Data

The seed data includes:

### Restaurants
1. **Pizza Palace** (pizzapalace.com) - All features enabled
2. **Burger Spot** (burgerspot.com) - Menu and orders only  
3. **Sushi Zen** (sushizen.com) - Menu only

### Users
- Restaurant owners, staff, and customers
- Pre-configured with different roles and permissions

### Menus
- Complete menu structures with categories and items
- Allergen and dietary information
- Realistic pricing and descriptions

### Orders
- Sample order history for Pizza Palace
- Different order statuses and types
- Payment integration examples

### Loyalty Data
- Points transactions and balances
- Reward definitions and redemptions
- Customer loyalty history

## Database Functions

### Utility Functions

- `get_user_loyalty_points(tenant_id, customer_id)` - Calculate current point balance
- `generate_order_number(tenant_id)` - Create unique order numbers
- `update_updated_at_column()` - Automatic timestamp updates

### Triggers

- Automatic search vector updates for menu items
- Loyalty points synchronization
- Order status history tracking
- Updated timestamp maintenance

## Performance Considerations

### Indexing Strategy
- Tenant-scoped indexes for multi-tenancy
- Composite indexes for common query patterns
- Partial indexes for active records only

### Query Optimization
- Views for complex aggregations
- Efficient filtering by tenant ID
- Optimized joins and subqueries

### Maintenance
- Automatic statistics updates
- Cleanup functions for expired data
- Regular VACUUM and ANALYZE operations

## Security

### Data Isolation
- Tenant ID required in all queries
- Application-level row security
- No cross-tenant data access

### Authentication
- Password hashing with bcrypt
- JWT token management
- Session tracking and cleanup

### Audit Logging
- All significant actions logged
- User identification and timestamps
- IP address and user agent tracking

## Backup and Recovery

### Backup Strategy
```bash
# Full database backup
pg_dump growplate > backup_$(date +%Y%m%d_%H%M%S).sql

# Schema only backup
pg_dump --schema-only growplate > schema_backup.sql

# Data only backup
pg_dump --data-only growplate > data_backup.sql
```

### Recovery
```bash
# Restore from backup
psql -d growplate_new -f backup_20241218_120000.sql
```

## Monitoring

### Key Metrics to Monitor
- Table sizes and growth rates
- Index usage and efficiency
- Query performance and slow queries
- Connection counts and active sessions

### Maintenance Queries
```sql
-- Check table sizes
SELECT schemaname, tablename, 
       pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
FROM pg_tables 
WHERE schemaname = 'public' 
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- Check index usage
SELECT schemaname, tablename, attname, n_distinct, correlation
FROM pg_stats
WHERE schemaname = 'public'
ORDER BY n_distinct DESC;

-- Check slow queries
SELECT query, mean_time, calls, total_time
FROM pg_stat_statements 
ORDER BY mean_time DESC 
LIMIT 10;
```

## Future Enhancements

### Planned Features
- Database sharding for extreme scale
- Read replicas for performance
- Automated backup and point-in-time recovery
- Advanced analytics and reporting views

### Migration System
- Automated schema migrations
- Version control for database changes
- Rollback capabilities
- Zero-downtime deployments

## Troubleshooting

### Common Issues

**Connection refused**
- Check PostgreSQL is running: `pg_isready`
- Verify connection parameters
- Check firewall and network settings

**Permission denied**
- Verify user has database access
- Check role permissions: `\du` in psql
- Ensure database ownership is correct

**Performance issues**
- Check query execution plans: `EXPLAIN ANALYZE`
- Monitor index usage
- Update table statistics: `ANALYZE`

**Disk space**
- Monitor database size growth
- Implement data retention policies
- Regular VACUUM operations

For additional help, check the application logs and PostgreSQL error logs.