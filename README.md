# BookClubCoins 📚

BookClubCoins (BCC) is a token reward distribution smart contract built on the Stacks blockchain using Clarity. It enables book clubs to reward members with tokens for completing books and writing reviews, creating an incentivized reading ecosystem.

## ✨ Features

- **SIP-010 Compliant**: Fully implements the Stacks Improvement Proposal 010 fungible token standard
- **Book Management**: Club owners can add and manage books with custom reward structures
- **Reading Rewards**: Automatic token distribution for book completion
- **Review System**: Additional rewards for submitting book reviews with 1-5 star ratings
- **Bonus Rewards**: Club owners can award bonus tokens for exceptional reviews
- **Club Membership**: Simple membership system for organizing readers
- **Flexible Rewards**: Customizable completion and review reward amounts per book
- **Secure Access Control**: Owner-only administrative functions with proper error handling

## 🔧 Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 2.0
- **Token Standard**: SIP-010 Fungible Token
- **Epoch**: 2.5
- **Token Symbol**: BCC
- **Token Name**: BookClub Coin
- **Decimals**: 6
- **Initial Supply**: 10,000 BCC (to contract owner)

### Default Reward Structure

- **Book Completion**: 1.0 BCC (1,000,000 micro-tokens)
- **Book Review**: 0.5 BCC (500,000 micro-tokens)
- **Bonus Review**: 0.25 BCC (250,000 micro-tokens)

## 🚀 Installation

### Prerequisites

- [Clarinet CLI](https://docs.hiro.so/clarinet/) installed
- [Node.js](https://nodejs.org/) (v16 or later)
- [Git](https://git-scm.com/)

### Setup

1. **Clone the repository**:
   ```bash
   git clone &lt;repository-url&gt;
   cd BookClubCoins
   ```

2. **Navigate to contract directory**:
   ```bash
   cd BookClubCoins_contract
   ```

3. **Install dependencies**:
   ```bash
   npm install
   ```

4. **Check contract syntax**:
   ```bash
   clarinet check
   ```

5. **Run tests**:
   ```bash
   npm test
   ```

## 📖 Usage Examples

### Basic Token Operations

```clarity
;; Check token balance
(contract-call? .BookClubCoins get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Transfer tokens
(contract-call? .BookClubCoins transfer u1000000 tx-sender 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG none)

;; Get total supply
(contract-call? .BookClubCoins get-total-supply)
```

### Book Club Management

```clarity
;; Add a new book (club owner only)
(contract-call? .BookClubCoins add-book 
  "The Great Gatsby" 
  "F. Scott Fitzgerald" 
  u2000000    ;; 2 BCC completion reward
  u1000000)   ;; 1 BCC review reward

;; Join a book club
(contract-call? .BookClubCoins join-club 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Complete a book (earns completion reward)
(contract-call? .BookClubCoins complete-book u1)

;; Submit a book review (earns review reward)
(contract-call? .BookClubCoins submit-review u1 u5)  ;; 5-star rating

;; Award bonus for exceptional review (club owner only)
(contract-call? .BookClubCoins award-bonus-review u1 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### Query Functions

```clarity
;; Get book information
(contract-call? .BookClubCoins get-book u1)

;; Check if user completed a book
(contract-call? .BookClubCoins get-book-completion u1 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Get book review details
(contract-call? .BookClubCoins get-book-review u1 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Check club membership
(contract-call? .BookClubCoins is-club-member 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

## 📋 Contract Functions Documentation

### SIP-010 Standard Functions

| Function | Type | Description |
|----------|------|-------------|
| `transfer` | public | Transfer tokens between addresses |
| `get-name` | read-only | Returns token name ("BookClub Coin") |
| `get-symbol` | read-only | Returns token symbol ("BCC") |
| `get-decimals` | read-only | Returns token decimals (6) |
| `get-balance` | read-only | Returns token balance for an address |
| `get-total-supply` | read-only | Returns total token supply |
| `get-token-uri` | read-only | Returns token metadata URI |

### Administrative Functions

| Function | Type | Access | Description |
|----------|------|--------|-------------|
| `mint` | public | Owner only | Mint tokens to specified address |

### Book Management Functions

| Function | Type | Access | Description |
|----------|------|--------|-------------|
| `add-book` | public | Any user | Add a new book with custom rewards |
| `deactivate-book` | public | Book owner | Deactivate a book (stops rewards) |

### Member Management Functions

| Function | Type | Access | Description |
|----------|------|--------|-------------|
| `join-club` | public | Any user | Join a book club |

### Reward Functions

| Function | Type | Access | Description |
|----------|------|--------|-------------|
| `complete-book` | public | Any user | Mark book as completed and earn rewards |
| `submit-review` | public | Completed readers | Submit review and earn rewards |
| `award-bonus-review` | public | Book owner | Award bonus tokens for quality reviews |

### Query Functions

| Function | Type | Description |
|----------|------|-------------|
| `get-book` | read-only | Get book information by ID |
| `get-book-completion` | read-only | Check completion status for user/book |
| `get-book-review` | read-only | Get review details for user/book |
| `is-club-member` | read-only | Check if user is club member |
| `get-next-book-id` | read-only | Get the next available book ID |

## 🚀 Deployment Guide

### Local Development (Simnet)

```bash
# Start Clarinet console
clarinet console

# Deploy and interact with contract
&gt;&gt; (contract-call? .BookClubCoins get-total-supply)
```

### Testnet Deployment

1. **Configure testnet settings** in `settings/Testnet.toml`
2. **Deploy to testnet**:
   ```bash
   clarinet deployments generate --testnet
   clarinet deployments apply --testnet
   ```

### Mainnet Deployment

1. **Configure mainnet settings** in `settings/Mainnet.toml`
2. **Deploy to mainnet**:
   ```bash
   clarinet deployments generate --mainnet
   clarinet deployments apply --mainnet
   ```

## 🔒 Security Notes

### Access Controls

- **Contract Owner**: Can mint tokens and has initial supply
- **Book Owners**: Can deactivate their books and award bonus reviews
- **Readers**: Can complete books and submit reviews (once per book)

### Error Handling

The contract includes comprehensive error handling with specific error codes:

- `ERR-OWNER-ONLY (u100)`: Function restricted to owner
- `ERR-NOT-TOKEN-OWNER (u101)`: Token transfer unauthorized
- `ERR-INSUFFICIENT-BALANCE (u102)`: Insufficient token balance
- `ERR-BOOK-NOT-FOUND (u103)`: Book does not exist
- `ERR-ALREADY-COMPLETED (u104)`: Book already completed by user
- `ERR-ALREADY-REVIEWED (u105)`: Book already reviewed by user
- `ERR-INVALID-AMOUNT (u106)`: Invalid amount or parameter
- `ERR-TRANSFER-FAILED (u107)`: Token transfer failed

### Security Best Practices

- ✅ Input validation on all public functions
- ✅ Proper access control implementation
- ✅ Prevention of double-spending rewards
- ✅ Safe arithmetic operations
- ✅ Comprehensive error handling
- ✅ SIP-010 standard compliance

### Audit Considerations

- Review reward calculation logic
- Verify access control implementations
- Test edge cases for book completion/review states
- Validate token minting restrictions
- Check for potential reentrancy issues

## 🧪 Testing

The project uses Vitest for testing with Clarinet SDK:

```bash
# Run all tests
npm test

# Run tests in watch mode
npm run test:watch

# Generate coverage report
npm run test:coverage
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/new-feature`
3. Commit changes: `git commit -am 'Add new feature'`
4. Push to branch: `git push origin feature/new-feature`
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For questions, issues, or contributions, please:
- Open an issue on GitHub
- Review the [Clarity documentation](https://docs.stacks.co/clarity/)
- Check the [Stacks documentation](https://docs.stacks.co/)

---

**Built with ❤️ for the reading community on Stacks blockchain**