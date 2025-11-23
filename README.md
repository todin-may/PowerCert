# PowerCert

Mints tokenized renewable energy certificates (RECs), ensuring immutable and transparent tracking of energy origin on-chain.

## Overview

PowerCert is a smart contract built on the Stacks blockchain that enables the creation, transfer, and retirement of Renewable Energy Certificates (RECs) as non-fungible tokens. The system provides a transparent and immutable ledger for tracking renewable energy generation, ownership, and environmental benefit claims.

## Features

- **NFT-based Certificates**: Each REC is minted as a unique non-fungible token with comprehensive metadata
- **Complete Certificate Lifecycle**: Support for minting, transferring, and retiring certificates
- **Producer Tracking**: Track all certificates issued to specific energy producers
- **Authorized Minter System**: Role-based access control for certificate issuance
- **Retirement Mechanism**: Permanent claim of environmental benefits with on-chain timestamp
- **Energy Statistics**: Track total certificates issued and cumulative energy certified
- **Immutable Records**: All certificate data stored permanently on-chain

## Technical Specifications

| Specification | Details |
|--------------|---------|
| Blockchain | Stacks |
| Language | Clarity |
| Token Standard | Non-Fungible Token (SIP-009 compatible) |
| Contract Version | 1.0.0 |

### Certificate Metadata Structure

Each certificate contains the following data:
- `producer`: Principal address of the energy producer
- `energy-amount-mwh`: Energy amount in megawatt-hours (uint)
- `energy-source`: Type of renewable energy (string, max 50 chars)
- `generation-date`: Block height of energy generation
- `location`: Generation facility location (string, max 100 chars)
- `retired`: Retirement status (boolean)
- `retired-by`: Principal who retired the certificate (optional)
- `retirement-date`: Block height of retirement (optional)

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-token-owner | Caller is not the certificate owner |
| u102 | err-certificate-not-found | Certificate ID does not exist |
| u103 | err-certificate-already-retired | Certificate has already been retired |
| u104 | err-invalid-energy-amount | Energy amount must be greater than zero |
| u105 | err-invalid-producer | Invalid producer address |
| u106 | err-unauthorized-minter | Caller is not authorized to mint certificates |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (for testing)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-username/PowerCert.git
cd PowerCert
```

2. Install dependencies:
```bash
cd PowerCert_contract
npm install
```

3. Verify the installation:
```bash
clarinet check
```

## Usage Examples

### Minting a Certificate

Only authorized minters or the contract owner can mint certificates:

```clarity
;; Mint a new REC for a solar energy producer
(contract-call? .PowerCert mint-certificate
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; producer address
    u1000                                        ;; 1000 MWh
    "solar"                                      ;; energy source
    u123456                                      ;; generation date (block height)
    "Solar Farm, California, USA"                ;; location
)
;; Returns: (ok u1) - certificate ID
```

### Transferring a Certificate

Certificate owners can transfer their RECs to other principals:

```clarity
;; Transfer certificate #1 to a new owner
(contract-call? .PowerCert transfer-certificate
    u1                                           ;; certificate ID
    'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE  ;; recipient address
)
;; Returns: (ok true)
```

### Retiring a Certificate

Retire a certificate to claim the environmental benefit:

```clarity
;; Retire certificate #1
(contract-call? .PowerCert retire-certificate u1)
;; Returns: (ok true)
```

### Querying Certificate Data

```clarity
;; Get certificate details
(contract-call? .PowerCert get-certificate u1)
;; Returns certificate metadata

;; Get current owner of a certificate
(contract-call? .PowerCert get-certificate-owner u1)
;; Returns: (some 'SP...)

;; Check if certificate is retired
(contract-call? .PowerCert is-certificate-retired u1)
;; Returns: (ok true) or (ok false)

;; Get all certificates for a producer
(contract-call? .PowerCert get-producer-certificates 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
;; Returns: (list u1 u2 u3 ...)

;; Get total statistics
(contract-call? .PowerCert get-total-certificates)
;; Returns: uint (total number of certificates)

(contract-call? .PowerCert get-total-energy-certified)
;; Returns: uint (total MWh certified)
```

### Managing Authorized Minters

Only the contract owner can manage authorized minters:

```clarity
;; Add an authorized minter
(contract-call? .PowerCert add-minter 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
;; Returns: (ok true)

;; Remove an authorized minter
(contract-call? .PowerCert remove-minter 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
;; Returns: (ok true)

;; Check if an address is authorized
(contract-call? .PowerCert is-authorized-minter 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
;; Returns: true or false
```

## Contract Functions Documentation

### Public Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `add-minter` | `(minter principal)` | Authorize a new address to mint certificates (owner only) |
| `remove-minter` | `(minter principal)` | Revoke minting authorization (owner only) |
| `mint-certificate` | `(producer principal) (energy-amount-mwh uint) (energy-source string) (generation-date uint) (location string)` | Create a new REC NFT |
| `transfer-certificate` | `(certificate-id uint) (recipient principal)` | Transfer certificate ownership |
| `retire-certificate` | `(certificate-id uint)` | Permanently retire a certificate |

### Read-Only Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `get-certificate` | `(certificate-id uint)` | `(optional {metadata})` | Get full certificate metadata |
| `get-certificate-owner` | `(certificate-id uint)` | `(optional principal)` | Get current certificate owner |
| `get-total-certificates` | none | `uint` | Total number of certificates minted |
| `get-total-energy-certified` | none | `uint` | Total MWh of energy certified |
| `get-producer-certificates` | `(producer principal)` | `(list 100 uint)` | List of certificate IDs for a producer |
| `is-certificate-retired` | `(certificate-id uint)` | `(response bool uint)` | Check retirement status |
| `is-authorized-minter` | `(address principal)` | `bool` | Check minting authorization |
| `get-contract-owner` | none | `principal` | Get contract owner address |

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
cd PowerCert_contract
clarinet console
```

2. Deploy and test the contract interactively in the REPL.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Generate and review deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

## Testing

Run the test suite:

```bash
cd PowerCert_contract
npm test
```

Or using Clarinet:

```bash
clarinet test
```

## Security Considerations

### Access Control

- **Contract Owner**: The deployer address has exclusive rights to manage authorized minters
- **Authorized Minters**: Only whitelisted addresses can mint new certificates
- **Certificate Owners**: Only the current owner can transfer or retire their certificates

### Certificate Integrity

- **Immutable Metadata**: Certificate data cannot be modified after minting
- **Retirement Finality**: Once retired, certificates cannot be transferred or re-used
- **On-chain Verification**: All certificate data is publicly verifiable

### Best Practices

1. **Verify Minter Authorization**: Before accepting certificates, verify the minting address is properly authorized
2. **Check Retirement Status**: Always verify a certificate is not retired before accepting transfers
3. **Producer Verification**: Consider implementing off-chain verification of energy producer credentials
4. **Key Management**: Secure private keys for authorized minter addresses
5. **Audit Trail**: Use block heights for generation and retirement dates to enable verification

### Known Limitations

- Maximum of 100 certificates tracked per producer in the producer-certificates map
- Energy source and location strings limited to 50 and 100 ASCII characters respectively
- No built-in mechanism for certificate expiration or validity periods

## Project Structure

```
PowerCert/
├── README.md
├── PowerCert_contract/
│   ├── Clarinet.toml
│   ├── contracts/
│   │   └── PowerCert.clar
│   ├── settings/
│   ├── tests/
│   ├── package.json
│   ├── tsconfig.json
│   └── vitest.config.js
└── .gitignore
```

## License

This project is open source. Please review the license file for details.

## Contributing

Contributions are welcome. Please submit pull requests with clear descriptions of changes and ensure all tests pass.

## Support

For questions, issues, or feature requests, please open an issue in the repository.
