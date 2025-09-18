# GrowPlate - Multi-Tenant Restaurant Management Platform

A comprehensive multi-tenant restaurant management platform providing order management, loyalty systems, and menu management for restaurants.

## Features

- 🏪 **Multi-tenancy**: Each restaurant operates as a separate tenant with domain-based resolution
- 📱 **Order Management**: Complete online ordering system with payment processing
- 🍽️ **Menu Management**: Full menu creation and management tools
- 🎯 **Loyalty System**: Customer loyalty points and rewards program
- 🔧 **Feature Flags**: Configurable features per tenant
- 💳 **Stripe Integration**: Secure payment processing

## Tech Stack

- **Frontend**: Next.js 14 with TypeScript and Tailwind CSS
- **Backend**: Node.js with Express-style API routes
- **Database**: PostgreSQL with full-text search
- **Cache**: Redis for performance optimization
- **Payments**: Stripe for payment processing
- **Testing**: Jest for unit tests, Playwright for E2E tests

## Getting Started

### Prerequisites

- Node.js 18+
- PostgreSQL 14+
- Redis 6+
- Stripe account (for payments)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd growplate
```

2. Install dependencies:
```bash
npm install
```

3. Set up environment variables:
```bash
cp .env.local.example .env.local
# Edit .env.local with your database and API credentials
```

4. Set up the database:
```bash
# Install PostgreSQL 14+ first, then:
npm run db:setup

# Or with sample data for development:
npm run db:setup:seed
```

5. Start the development server:
```bash
npm run dev
```

Visit [http://localhost:3000](http://localhost:3000) to see the application.

## Development

### Available Scripts

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm run start` - Start production server
- `npm run lint` - Run ESLint
- `npm run type-check` - Run TypeScript type checking
- `npm run test` - Run unit tests
- `npm run test:watch` - Run tests in watch mode
- `npm run test:e2e` - Run end-to-end tests

### Project Structure

```
src/
├── components/          # Reusable UI components
│   ├── ui/             # Basic UI components
│   ├── forms/          # Form components
│   └── layout/         # Layout components
├── pages/              # Next.js pages and API routes
│   ├── api/            # API endpoints
│   ├── admin/          # Admin dashboard pages
│   └── ...             # Other pages
├── hooks/              # Custom React hooks
├── lib/                # Utility functions and configurations
├── store/              # State management
├── types/              # TypeScript type definitions
└── styles/             # CSS styles
```

## Multi-Tenancy

GrowPlate uses domain-based tenant resolution. Each restaurant can have:

- Custom domain (e.g., `restaurant.com`)
- Subdomain (e.g., `restaurant.growplate.com`)

The application automatically resolves the tenant from the request hostname and provides isolated data and features.

## Feature Flags

Features can be enabled/disabled per tenant:

- **orders**: Order management system
- **menu**: Menu management system  
- **loyalty**: Customer loyalty program

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is proprietary and confidential.

## Support

For support and questions, please contact the development team.