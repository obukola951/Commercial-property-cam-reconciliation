# Commercial Property CAM Reconciliation

A real estate management platform built on the Stacks blockchain for calculating tenant common area maintenance (CAM) charges with year-end reconciliation and adjustments.

## Overview

This smart contract system manages the complex process of CAM charge calculation, tracking, and reconciliation for commercial properties. The platform handles operating expense allocation, tenant billing, year-end reconciliations, and dispute resolution, providing transparency and accuracy in multi-tenant property management.

## Key Features

### Operating Expense Management
- **Expense Tracking**: Record all common area operating expenses by category
- **Budget Management**: Set annual operating budgets and track variances
- **Expense Categorization**: Organize expenses by type (maintenance, utilities, insurance, taxes, etc.)
- **Real-time Monitoring**: Track expenses throughout the year

### Tenant CAM Calculations
- **Pro-rata Share Calculation**: Determine tenant's proportionate share based on square footage
- **Monthly Billing**: Calculate and track monthly CAM estimates
- **Expense Allocation**: Distribute common area costs fairly across tenants
- **Lease Integration**: Support various CAM calculation methods per lease terms

### Year-End Reconciliation
- **Actual vs. Estimated**: Compare actual expenses to estimated billings
- **Adjustment Calculations**: Determine credits or additional charges owed
- **Reconciliation Reports**: Generate detailed year-end reconciliation statements
- **Audit Trail**: Maintain complete records of all calculations

### Tenant Adjustments
- **Credit Processing**: Handle year-end credits when estimates exceed actuals
- **Additional Billing**: Process additional charges when actuals exceed estimates
- **Payment Tracking**: Monitor adjustment payment status
- **Installment Plans**: Support phased payment of large adjustments

### Dispute Resolution
- **Dispute Filing**: Allow tenants to challenge reconciliation calculations
- **Documentation**: Maintain records of dispute details and supporting evidence
- **Resolution Tracking**: Monitor dispute status through resolution
- **Audit Support**: Provide complete documentation for tenant audits

## Contract Functions

### Administrative Functions
- `initialize-property`: Set up property with basic information
- `update-administrator`: Transfer administrative rights
- `set-fiscal-year`: Configure fiscal year dates

### Tenant Management
- `register-tenant`: Add tenant with square footage and lease terms
- `update-tenant-allocation`: Modify tenant's pro-rata share
- `deactivate-tenant`: Remove tenant from billing calculations

### Expense Management
- `record-operating-expense`: Log common area operating expenses
- `set-annual-budget`: Establish operating budget for fiscal year
- `categorize-expense`: Assign expenses to specific categories
- `adjust-expense`: Correct or modify recorded expenses

### CAM Calculation Functions
- `calculate-monthly-cam`: Determine monthly CAM estimates for tenants
- `record-cam-payment`: Track tenant CAM payments
- `calculate-pro-rata-share`: Determine tenant's proportionate share

### Reconciliation Functions
- `perform-year-end-reconciliation`: Execute annual reconciliation process
- `calculate-tenant-adjustment`: Determine credits or additional charges
- `approve-reconciliation`: Finalize reconciliation calculations
- `distribute-reconciliation-statements`: Issue statements to tenants

### Dispute Management Functions
- `file-cam-dispute`: Submit tenant dispute of reconciliation
- `add-dispute-documentation`: Attach supporting evidence
- `resolve-dispute`: Close dispute with resolution details
- `update-dispute-status`: Modify dispute processing status

### Query Functions
- `get-property-details`: Retrieve property information
- `get-tenant-details`: Access tenant data and allocation
- `get-expense-summary`: View expense totals by category
- `get-reconciliation-status`: Check reconciliation progress
- `get-tenant-adjustment`: Retrieve adjustment calculations
- `get-dispute-details`: Access dispute information

## Data Structures

### Property Information
- Property ID and address
- Total leasable square footage
- Fiscal year configuration
- Administrator information

### Tenant Records
- Tenant ID and business name
- Leased square footage
- Pro-rata share percentage
- Lease terms and CAM methodology
- Active status

### Operating Expenses
- Expense ID and timestamp
- Category and description
- Amount and vendor
- Allocation method
- Fiscal year

### CAM Calculations
- Calculation period
- Estimated vs. actual amounts
- Per-square-foot rates
- Tenant allocations

### Reconciliation Records
- Fiscal year
- Total expenses
- Total billings
- Net adjustments by tenant
- Approval status

### Disputes
- Dispute ID and tenant
- Amount contested
- Filing date and status
- Resolution details
- Supporting documentation

## Usage Examples

### Register Tenant
```clarity
(register-tenant 
  u101 
  "ABC Corporation" 
  u5000 
  u50000)
```

### Record Operating Expense
```clarity
(record-operating-expense 
  "Landscaping" 
  u2500 
  "Monthly grounds maintenance")
```

### Perform Year-End Reconciliation
```clarity
(perform-year-end-reconciliation 
  u2024 
  u250000 
  u240000)
```

### File CAM Dispute
```clarity
(file-cam-dispute 
  u101 
  u5000 
  "Incorrect allocation of roof repair costs")
```

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Type**: Smart contract for commercial real estate operations
- **Standards**: Commercial lease accounting principles

## Security Features

- Role-based access control for property managers and administrators
- Immutable expense and calculation records
- Transparent allocation methodologies
- Dispute tracking and audit trails
- Tenant data protection

## Benefits

### For Property Managers
- **Automated Calculations**: Reduce manual calculation errors
- **Transparent Process**: Provide clear audit trail for tenants
- **Efficient Reconciliation**: Streamline year-end process
- **Dispute Management**: Track and resolve challenges systematically

### For Tenants
- **Transparency**: View expense allocations and calculations
- **Accuracy**: Benefit from automated, consistent calculations
- **Dispute Rights**: Formal process for challenging calculations
- **Documentation**: Access complete expense records

### For Property Owners
- **Cost Recovery**: Ensure accurate recovery of operating expenses
- **Compliance**: Maintain proper documentation for audits
- **Tenant Relations**: Improve trust through transparency
- **Financial Accuracy**: Precise tracking of income and expenses

## Compliance

This system supports compliance with:
- Commercial lease accounting standards
- Generally Accepted Accounting Principles (GAAP)
- Local property management regulations
- Lease agreement CAM provisions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment
- Understanding of commercial real estate CAM calculations

### Installation
```bash
git clone <repository-url>
cd Commercial-property-cam-reconciliation
clarinet check
```

### Testing
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy
```

## Integration Points

- **Property Management Systems**: Import tenant and lease data
- **Accounting Software**: Export expense and billing data
- **Banking Systems**: Payment processing and tracking
- **Document Management**: Store invoices and supporting documentation

## CAM Calculation Methodologies

The platform supports multiple CAM calculation approaches:
- **Base Year Stop**: Tenant pays share of expenses over base year amount
- **Expense Stop**: Tenant pays share of expenses over specified amount
- **Full Pass-Through**: Tenant pays proportionate share of all expenses
- **Fixed CAM**: Tenant pays predetermined fixed amount
- **Gross Lease**: No CAM charges (expenses included in base rent)

## Future Enhancements

- Integration with automated invoice processing
- Predictive budget modeling and variance analysis
- Multi-property portfolio management
- Automated tenant notifications and reminders
- Real-time dashboard and reporting
- Mobile app for tenant expense review

## Support

For questions or issues, please contact the development team or submit an issue in the repository.

## License

This project is licensed under the terms specified in the LICENSE file.
