# VintageVault

VintageVault is a secure escrow system smart contract built on the Stacks blockchain for facilitating collectibles and vintage item transactions. The contract enables trustless peer-to-peer transactions by holding funds in escrow until delivery confirmation.

## Features

- **Secure Escrow System**: Funds are held in the contract until buyer confirms delivery
- **Multi-party Transactions**: Supports seller, buyer, and contract owner roles
- **Transaction History**: Complete audit trail of all escrow transactions
- **Dispute Resolution**: Emergency refund capability for dispute resolution
- **User Management**: Track all escrows associated with each user
- **Status Tracking**: Real-time status updates (pending, completed, cancelled, refunded)
- **STX Integration**: Native Stacks (STX) token support for payments

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0
- **Clarity Version**: 2
- **Epoch**: 2.5

## Project Structure

```
VintageVault/
├── README.md
└── VintageVault_contract/
    ├── contracts/
    │   └── VintageVault.clar       # Main contract file
    ├── tests/
    │   └── VintageVault.test.ts    # Unit tests
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    ├── Clarinet.toml               # Clarinet configuration
    ├── package.json
    ├── tsconfig.json
    └── vitest.config.js
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks development toolkit
- [Node.js](https://nodejs.org/) (v16 or later)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd VintageVault
```

2. Navigate to the contract directory:
```bash
cd VintageVault_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

## Usage Examples

### Creating an Escrow

```clarity
;; Seller creates an escrow for a vintage watch
(contract-call? .VintageVault create-escrow
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; buyer address
    "Vintage Rolex Submariner 1965"                 ;; item description
    u1000000)                                        ;; amount in microSTX
```

### Confirming Delivery

```clarity
;; Buyer confirms receipt and releases funds
(contract-call? .VintageVault confirm-delivery u1)  ;; escrow ID
```

### Cancelling an Escrow

```clarity
;; Seller cancels pending escrow
(contract-call? .VintageVault cancel-escrow u1)     ;; escrow ID
```

### Querying Escrow Details

```clarity
;; Get escrow information
(contract-call? .VintageVault get-escrow u1)

;; Get user's escrows
(contract-call? .VintageVault get-user-escrows 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### `create-escrow`
Creates a new escrow transaction.
- **Parameters**:
  - `buyer` (principal): Buyer's wallet address
  - `item-description` (string-ascii 256): Description of the item
  - `amount` (uint): Amount in microSTX to be escrowed
- **Returns**: Escrow ID on success
- **Access**: Seller only

#### `confirm-delivery`
Confirms item delivery and releases funds to seller.
- **Parameters**:
  - `escrow-id` (uint): ID of the escrow transaction
- **Returns**: Boolean success indicator
- **Access**: Buyer only

#### `cancel-escrow`
Cancels pending escrow and refunds seller.
- **Parameters**:
  - `escrow-id` (uint): ID of the escrow transaction
- **Returns**: Boolean success indicator
- **Access**: Seller only

#### `emergency-refund`
Emergency refund for dispute resolution.
- **Parameters**:
  - `escrow-id` (uint): ID of the escrow transaction
  - `refund-to` (principal): Address to receive refund
- **Returns**: Boolean success indicator
- **Access**: Contract owner only

### Read-Only Functions

#### `get-escrow`
Retrieves escrow details by ID.
- **Parameters**:
  - `escrow-id` (uint): ID of the escrow transaction
- **Returns**: Escrow data or none

#### `get-user-escrows`
Gets list of escrow IDs for a user.
- **Parameters**:
  - `user` (principal): User's wallet address
- **Returns**: List of escrow IDs

#### `get-next-escrow-id`
Returns the next available escrow ID.
- **Returns**: Next escrow ID (uint)

#### `is-user-in-escrow`
Checks if user is involved in specific escrow.
- **Parameters**:
  - `user` (principal): User's wallet address
  - `escrow-id` (uint): ID of the escrow transaction
- **Returns**: Boolean

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action restricted to contract owner |
| u101 | `err-not-found` | Escrow not found |
| u102 | `err-already-exists` | Resource already exists |
| u103 | `err-unauthorized` | Unauthorized access attempt |
| u104 | `err-invalid-status` | Invalid escrow status for operation |
| u105 | `err-insufficient-amount` | Insufficient amount for transaction |
| u106 | `err-transfer-failed` | STX transfer failed |

## Testing

Run the test suite:

```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

## Deployment Guide

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --devnet
clarinet deployments apply -p deployments/default.devnet-plan.yaml
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

## Security Notes

### Security Features
- **Fund Safety**: Funds are held securely in the contract until delivery confirmation
- **Access Control**: Role-based permissions for different operations
- **Status Validation**: Strict status checks prevent invalid state transitions
- **Emergency Mechanisms**: Contract owner can resolve disputes through emergency refunds

### Security Considerations
- **Contract Owner**: The deploying address becomes the contract owner with emergency refund privileges
- **Immutable Deployment**: Contract cannot be upgraded once deployed - ensure thorough testing
- **STX Transfers**: All transfers are atomic and validated by the Stacks blockchain
- **Front-running**: Consider transaction ordering when creating time-sensitive escrows

### Best Practices
- Always verify escrow details before confirming delivery
- Use detailed item descriptions for clear transaction records
- Test all interactions on devnet/testnet before mainnet deployment
- Monitor escrow status and resolve disputes promptly
- Keep private keys secure and use hardware wallets for high-value transactions

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is open source. Please review the license terms before use.

## Support

For questions, issues, or contributions, please open an issue in the repository or contact the development team.