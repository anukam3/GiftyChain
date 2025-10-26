# GiftyChain

A mystery NFT gifting system built on the Stacks blockchain that enables users to create time-locked or interaction-based mystery gifts. GiftyChain allows senders to create unique NFT gifts that recipients can unlock either after a specified block height or through direct interaction with the contract.

## Overview

GiftyChain introduces a novel approach to NFT gifting by combining the surprise element of mystery boxes with blockchain-based time locks. Senders can attach personalized messages and metadata to gifts, creating memorable digital experiences for recipients.

## Features

- **Time-Locked Mystery Gifts**: Create NFT gifts that unlock after a specific Stacks block height
- **Interaction-Based Unlocking**: Recipients can unlock gifts immediately through contract interaction
- **Personalized Messages**: Attach up to 256 ASCII characters of message content to each gift
- **Metadata Support**: Link custom metadata URIs for rich NFT content
- **SIP-009 Compliant**: Fully compatible with the Stacks NFT standard
- **Gift Management**: Senders can cancel unclaimed gifts
- **Claim System**: Two-step process (unlock then claim) for recipient security
- **On-Chain Tracking**: Complete gift lifecycle tracking from creation to claim

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Standard**: SIP-009 NFT
- **Clarity Version**: 3
- **Epoch**: Latest

### Contract Architecture

The contract implements a non-fungible token called `mystery-gift` with comprehensive metadata storage:

```clarity
Gift Structure:
- sender: principal
- recipient: principal
- unlock-time: uint (block height)
- unlocked: bool
- claimed: bool
- message: string-ascii 256
- metadata-uri: string-ascii 256
- created-at: uint (block height)
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) 2.0 or later
- Node.js 16+ (for development tools)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GiftyChain
```

2. Navigate to the contract directory:
```bash
cd GiftyChain_contract
```

3. Install dependencies (if any):
```bash
npm install
```

4. Verify contract integrity:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Creating a Mystery Gift

To create a gift that unlocks at block height 150000:

```clarity
(contract-call? .GiftyChain create-gift
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
  u150000                                      ;; unlock-time (block height)
  "Happy Birthday! Open this on your special day"  ;; message
  "ipfs://QmXxxx..."                           ;; metadata-uri
)
```

### Unlocking a Gift (Time-Based)

Recipients can unlock gifts after the unlock-time has passed:

```clarity
(contract-call? .GiftyChain unlock-gift u1)  ;; token-id
```

### Unlocking a Gift (Interaction-Based)

Recipients can unlock gifts immediately through interaction:

```clarity
(contract-call? .GiftyChain interact-and-unlock u1)  ;; token-id
```

### Claiming an Unlocked Gift

After unlocking, recipients must claim to receive the NFT:

```clarity
(contract-call? .GiftyChain claim-gift u1)  ;; token-id
```

### Checking Gift Status

Query gift details:

```clarity
(contract-call? .GiftyChain get-gift-details u1)
(contract-call? .GiftyChain is-unlocked u1)
(contract-call? .GiftyChain is-claimed u1)
```

### Canceling a Gift

Senders can cancel unclaimed gifts:

```clarity
(contract-call? .GiftyChain cancel-gift u1)  ;; token-id
```

## Contract Functions Documentation

### Public Functions

#### `create-gift`
Creates a new mystery gift NFT.

**Parameters:**
- `recipient` (principal): The address that will receive the gift
- `unlock-time` (uint): Block height when the gift becomes unlockable
- `message` (string-ascii 256): Personal message from sender
- `metadata-uri` (string-ascii 256): URI pointing to NFT metadata

**Returns:** `(ok token-id)` on success

**Errors:**
- `err-invalid-unlock-time` (u106): Unlock time must be in the future

---

#### `unlock-gift`
Unlocks a gift after the specified unlock-time has passed.

**Parameters:**
- `token-id` (uint): The ID of the gift to unlock

**Returns:** `(ok true)` on success

**Errors:**
- `err-gift-not-found` (u104): Gift does not exist
- `err-not-recipient` (u102): Caller is not the recipient
- `err-already-unlocked` (u103): Gift already unlocked
- `err-still-locked` (u105): Unlock time has not yet passed

---

#### `interact-and-unlock`
Unlocks a gift immediately through interaction, bypassing time lock.

**Parameters:**
- `token-id` (uint): The ID of the gift to unlock

**Returns:** `(ok true)` on success

**Errors:**
- `err-gift-not-found` (u104): Gift does not exist
- `err-not-recipient` (u102): Caller is not the recipient
- `err-already-unlocked` (u103): Gift already unlocked

---

#### `claim-gift`
Claims an unlocked gift, transferring the NFT to the recipient.

**Parameters:**
- `token-id` (uint): The ID of the gift to claim

**Returns:** `(ok true)` on success

**Errors:**
- `err-gift-not-found` (u104): Gift does not exist
- `err-not-recipient` (u102): Caller is not the recipient
- `err-already-claimed` (u107): Gift already claimed
- `err-still-locked` (u105): Gift must be unlocked before claiming

---

#### `cancel-gift`
Cancels an unclaimed gift and burns the NFT (sender only).

**Parameters:**
- `token-id` (uint): The ID of the gift to cancel

**Returns:** `(ok true)` on success

**Errors:**
- `err-gift-not-found` (u104): Gift does not exist
- `err-not-token-owner` (u101): Caller is not the sender
- `err-already-claimed` (u107): Cannot cancel claimed gifts

---

#### `transfer`
Transfers an NFT (SIP-009 compliance).

**Parameters:**
- `token-id` (uint): The token to transfer
- `sender` (principal): Current owner
- `recipient` (principal): New owner

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-token-owner` (u101): Caller is not the sender

---

### Read-Only Functions

#### `get-gift-details`
Retrieves complete gift information.

**Parameters:**
- `token-id` (uint): The gift ID

**Returns:** `(ok (some gift-data))` or `(ok none)`

---

#### `is-unlocked`
Checks if a gift is unlocked.

**Parameters:**
- `token-id` (uint): The gift ID

**Returns:** `(ok bool)` or error

---

#### `is-claimed`
Checks if a gift has been claimed.

**Parameters:**
- `token-id` (uint): The gift ID

**Returns:** `(ok bool)` or error

---

#### `get-last-token-id`
Returns the most recently minted token ID.

**Returns:** `(ok uint)`

---

#### `get-owner`
Returns the current owner of a token.

**Parameters:**
- `token-id` (uint): The token ID

**Returns:** `(ok (some principal))` or `(ok none)`

---

#### `get-token-uri`
Returns the metadata URI for a token.

**Parameters:**
- `token-id` (uint): The token ID

**Returns:** `(ok (some string-ascii))` or `(ok none)`

---

### SIP-009 Functions

The contract implements the following SIP-009 standard functions:
- `get-last-token-id-sip009`
- `get-token-uri-sip009`
- `get-owner-sip009`

## Deployment Guide

### Development Network (Devnet)

1. Start the local devnet:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure your wallet in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Perform security audit (recommended)

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract on Stacks explorer

### Post-Deployment

- Document the deployed contract address
- Update frontend applications with contract address
- Test all public functions on the deployed network
- Monitor initial transactions for issues

## Security Notes

### Access Control

- Only recipients can unlock and claim gifts
- Only senders can cancel unclaimed gifts
- NFT ownership is tracked through Clarity's native NFT system

### Time-Lock Considerations

- Unlock times are based on Stacks block heights, not timestamps
- Block heights are immutable and cannot be manipulated
- Recipients should verify unlock-time before accepting gifts
- Interaction-based unlocking bypasses time locks (design feature)

### Best Practices

1. **Validate Block Heights**: Always ensure unlock-time is reasonable and in the future
2. **Metadata Storage**: Use decentralized storage (IPFS, Arweave) for metadata URIs
3. **Message Content**: Be aware that messages are stored on-chain and publicly visible
4. **Testing**: Thoroughly test on devnet/testnet before mainnet deployment
5. **Gift Cancellation**: Senders should only cancel gifts with valid reasons
6. **Two-Step Claiming**: The unlock/claim separation prevents accidental early claims

### Known Limitations

- Messages are limited to 256 ASCII characters
- Metadata URIs are limited to 256 ASCII characters
- Once claimed, gifts cannot be returned to sender
- Interaction unlock feature allows immediate unlocking (by design)
- No built-in encryption for messages (implement client-side if needed)

### Audit Recommendations

Before mainnet deployment, consider:
- Professional smart contract audit
- Comprehensive test coverage
- Formal verification of critical functions
- Security review of unlock mechanisms
- Gas optimization analysis

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-token-owner | Caller is not the token owner |
| u102 | err-not-recipient | Caller is not the designated recipient |
| u103 | err-already-unlocked | Gift has already been unlocked |
| u104 | err-gift-not-found | Gift with specified ID does not exist |
| u105 | err-still-locked | Gift is still locked and cannot be claimed |
| u106 | err-invalid-unlock-time | Unlock time must be in the future |
| u107 | err-already-claimed | Gift has already been claimed |
| u108 | err-transfer-failed | NFT transfer operation failed |

## Development

### Project Structure

```
GiftyChain/
├── GiftyChain_contract/
│   ├── contracts/
│   │   └── GiftyChain.clar
│   ├── settings/
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── Clarinet.toml
│   └── package.json
└── README.md
```

### Testing

Create test files in `tests/` directory:

```bash
clarinet test
```

### Console Testing

Interactive testing:

```bash
clarinet console
```

Example console commands:
```clarity
(contract-call? .GiftyChain create-gift 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u100 "Test" "ipfs://test")
(contract-call? .GiftyChain get-gift-details u1)
```

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

Please refer to the LICENSE file in the repository.

## Support

For questions, issues, or feature requests, please open an issue on the project repository.

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging the SIP-009 NFT standard for interoperability and ecosystem compatibility.
