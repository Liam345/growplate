#!/bin/bash

# GrowPlate Database Setup Script
# This script sets up the PostgreSQL database for GrowPlate

set -e  # Exit on any error

# Default values
DB_HOST=${DB_HOST:-localhost}
DB_PORT=${DB_PORT:-5432}
DB_USER=${DB_USER:-postgres}
DB_NAME=${DB_NAME:-growplate}
DB_ADMIN_USER=${DB_ADMIN_USER:-postgres}

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if PostgreSQL is running
check_postgres() {
    print_status "Checking PostgreSQL connection..."
    if pg_isready -h $DB_HOST -p $DB_PORT -U $DB_ADMIN_USER > /dev/null 2>&1; then
        print_success "PostgreSQL is running and accessible"
        return 0
    else
        print_error "Cannot connect to PostgreSQL at $DB_HOST:$DB_PORT"
        print_error "Please ensure PostgreSQL is running and accessible"
        return 1
    fi
}

# Function to create database if it doesn't exist
create_database() {
    print_status "Checking if database '$DB_NAME' exists..."
    
    if psql -h $DB_HOST -p $DB_PORT -U $DB_ADMIN_USER -lqt | cut -d \| -f 1 | grep -qw $DB_NAME; then
        print_warning "Database '$DB_NAME' already exists"
        read -p "Do you want to drop and recreate it? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            print_status "Dropping existing database..."
            psql -h $DB_HOST -p $DB_PORT -U $DB_ADMIN_USER -c "DROP DATABASE IF EXISTS $DB_NAME;"
            print_status "Creating new database..."
            psql -h $DB_HOST -p $DB_PORT -U $DB_ADMIN_USER -c "CREATE DATABASE $DB_NAME;"
            print_success "Database '$DB_NAME' recreated"
        else
            print_status "Using existing database '$DB_NAME'"
        fi
    else
        print_status "Creating database '$DB_NAME'..."
        psql -h $DB_HOST -p $DB_PORT -U $DB_ADMIN_USER -c "CREATE DATABASE $DB_NAME;"
        print_success "Database '$DB_NAME' created"
    fi
}

# Function to run SQL file
run_sql_file() {
    local file=$1
    local description=$2
    
    print_status "$description..."
    if psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -f "$file" > /dev/null 2>&1; then
        print_success "$description completed"
    else
        print_error "$description failed"
        return 1
    fi
}

# Function to setup schema
setup_schema() {
    print_status "Setting up database schema..."
    run_sql_file "$(dirname "$0")/schema.sql" "Creating tables and functions"
}

# Function to create indexes
create_indexes() {
    print_status "Creating performance indexes..."
    run_sql_file "$(dirname "$0")/indexes.sql" "Creating indexes"
}

# Function to seed data
seed_data() {
    print_status "Seeding sample data..."
    if [[ $1 == "--with-seed" ]] || [[ $1 == "-s" ]]; then
        run_sql_file "$(dirname "$0")/seed.sql" "Inserting sample data"
    else
        print_warning "Skipping sample data (use --with-seed or -s to include)"
    fi
}

# Function to verify setup
verify_setup() {
    print_status "Verifying database setup..."
    
    # Check if main tables exist
    local tables=("tenants" "users" "menu_items" "orders" "loyalty_transactions")
    for table in "${tables[@]}"; do
        if psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -c "\dt $table" > /dev/null 2>&1; then
            print_success "Table '$table' exists"
        else
            print_error "Table '$table' not found"
            return 1
        fi
    done
    
    # Check if extensions are enabled
    local extensions=("uuid-ossp" "pg_trgm")
    for ext in "${extensions[@]}"; do
        if psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -c "SELECT 1 FROM pg_extension WHERE extname = '$ext'" | grep -q 1; then
            print_success "Extension '$ext' is enabled"
        else
            print_error "Extension '$ext' not found"
            return 1
        fi
    done
    
    print_success "Database setup verification completed"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -h, --help          Show this help message"
    echo "  -s, --with-seed     Include sample data"
    echo "  --skip-indexes      Skip index creation (faster setup)"
    echo "  --verify-only       Only verify existing setup"
    echo ""
    echo "Environment Variables:"
    echo "  DB_HOST             Database host (default: localhost)"
    echo "  DB_PORT             Database port (default: 5432)"
    echo "  DB_USER             Database user (default: postgres)"
    echo "  DB_NAME             Database name (default: growplate)"
    echo "  DB_ADMIN_USER       Admin user for database creation (default: postgres)"
    echo ""
    echo "Examples:"
    echo "  $0                  Basic setup without sample data"
    echo "  $0 --with-seed      Setup with sample data"
    echo "  $0 --verify-only    Verify existing setup"
    echo ""
}

# Main function
main() {
    local with_seed=false
    local skip_indexes=false
    local verify_only=false
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_usage
                exit 0
                ;;
            -s|--with-seed)
                with_seed=true
                shift
                ;;
            --skip-indexes)
                skip_indexes=true
                shift
                ;;
            --verify-only)
                verify_only=true
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                show_usage
                exit 1
                ;;
        esac
    done
    
    echo "==========================================="
    echo "    GrowPlate Database Setup"
    echo "==========================================="
    echo "Database: $DB_NAME"
    echo "Host: $DB_HOST:$DB_PORT"
    echo "User: $DB_USER"
    echo "==========================================="
    
    # Verify only mode
    if [[ $verify_only == true ]]; then
        check_postgres && verify_setup
        exit $?
    fi
    
    # Full setup
    check_postgres || exit 1
    create_database || exit 1
    setup_schema || exit 1
    
    if [[ $skip_indexes != true ]]; then
        create_indexes || exit 1
    fi
    
    if [[ $with_seed == true ]]; then
        seed_data --with-seed || exit 1
    fi
    
    verify_setup || exit 1
    
    echo ""
    echo "==========================================="
    print_success "Database setup completed successfully!"
    echo "==========================================="
    echo ""
    echo "Next steps:"
    echo "1. Update your .env.local file with database connection details"
    echo "2. Start your application with: npm run dev"
    echo ""
    if [[ $with_seed == true ]]; then
        echo "Sample data includes:"
        echo "- 3 restaurants: Pizza Palace, Burger Spot, Sushi Zen"
        echo "- Test users with different roles"
        echo "- Sample menus and orders"
        echo "- Loyalty data for Pizza Palace"
        echo ""
    fi
}

# Check if script is being sourced or executed
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi