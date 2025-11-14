
A blockchain-based incentive platform that rewards individuals and organizations for participating in recycling activities through verified drop-off scans and token distribution.

## Overview

This smart contract system enables communities to build sustainable recycling habits by providing tangible rewards for verified recycling actions. Participants earn tokens when they drop off recyclable materials at registered collection centers, which can be redeemed for benefits or transferred within the ecosystem.

## Core Features

### User Registration & Management
- Register participants with unique identities
- Track individual recycling statistics and earned rewards
- Maintain lifetime contribution metrics

### Drop-Off Center Registration
- Register authorized recycling collection centers
- Track center-specific collection data
- Manage center activation status

### Verified Recycling Submissions
- Submit recycling actions with material type and weight
- Verify submissions through registered drop-off centers
- Calculate rewards based on material type and quantity

### Token Reward System
- Automated token distribution for verified recycling
- Flexible reward multipliers based on material type
- Transparent reward calculation methodology

### Redemption Mechanism
- Redeem earned tokens for benefits
- Track redemption history
- Prevent double-spending with balance checks

### Administrative Controls
- Configure reward rates per material type
- Manage system parameters
- Emergency pause functionality

## Material Types Supported

- **Plastic** - Bottles, containers, packaging
- **Glass** - Bottles, jars, containers
- **Paper** - Cardboard, newspapers, office paper
- **Metal** - Aluminum cans, steel containers
- **Electronic** - E-waste, batteries, components

## Token Economics

Tokens are distributed based on:
1. Material type (different materials have different multipliers)
2. Weight of recyclables (measured in kilograms)
3. Current reward rate configuration

Formula: `tokens = weight × material_multiplier × base_rate`

## Security Measures

- Only registered centers can verify submissions
- Duplicate submission prevention
- Balance verification before redemption
- Administrative access controls
- Input validation on all functions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project
cd waste-to-earn-recycling

# Check contracts
clarinet check

# Run tests
clarinet test
```

### Development

```bash
# Create new contract
clarinet contract new <name>

# Validate syntax
clarinet check

# Run tests
clarinet test
```

## Contract Functions

### Public Functions

#### `register-user`
Register a new participant in the recycling rewards program.

#### `register-dropoff-center`
Register an authorized recycling collection center.

#### `submit-recycling`
Submit a recycling action for verification and reward.

#### `verify-submission`
Verify a recycling submission (center-only function).

#### `redeem-tokens`
Redeem earned tokens for benefits.

#### `update-material-rate`
Update reward multiplier for specific material types (admin-only).

### Read-Only Functions

#### `get-user-balance`
Check token balance for a user.

#### `get-user-stats`
Retrieve comprehensive statistics for a user.

#### `get-center-info`
Get information about a drop-off center.

#### `get-submission-details`
View details of a specific recycling submission.

#### `get-material-rate`
Check current reward rate for a material type.

## Project Structure

```
waste-to-earn-recycling/
├── contracts/
│   └── waste-to-earn.clar
├── tests/
│   └── waste-to-earn_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage Examples

### Registering as a User
```clarity
(contract-call? .waste-to-earn register-user)
```

### Submitting Recycling
```clarity
(contract-call? .waste-to-earn submit-recycling u1 "plastic" u5)
```

### Checking Balance
```clarity
(contract-call? .waste-to-earn get-user-balance tx-sender)
```

## Deployment

1. Configure network settings in `settings/` directory
2. Update `Clarinet.toml` with contract details
3. Deploy using Clarinet or Stacks CLI
4. Initialize contract with admin address

## Contributing

Contributions are welcome. Please ensure all tests pass and code follows Clarity best practices.

## License

MIT License

## Support

For questions or issues, please open an issue in the repository.
