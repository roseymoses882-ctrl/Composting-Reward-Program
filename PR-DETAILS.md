# Smart Contracts for Blockchain Composting Rewards

## Overview

This pull request introduces two Clarity smart contracts that enable a blockchain-based composting reward system. The system tracks household composting activities, verifies quality, and distributes fungible tokens that can be redeemed for municipal services.

## Contracts Added

### 1. compost-logger.clar (239 lines)

A comprehensive logging system for tracking composting activities with the following features:

**Core Functionality:**
- User registration and profile management
- Compost entry logging with weight and quality scores
- Quality verification system with authorized verifiers
- Historical tracking of all composting activities
- Frequency scoring based on user participation

**Key Features:**
- Minimum weight validation (100g threshold)
- Quality score range enforcement (0-100)
- User statistics aggregation (total weight, entries, average quality)
- Verifier authorization system
- Global metrics tracking (total weight, entries, users)

**Public Functions:**
- `register-user()` - Register a new user in the system
- `log-compost(weight, quality-score)` - Record a compost entry
- `verify-compost-entry(user, entry-id)` - Verify an entry (verifiers only)
- `add-verifier(principal)` - Add authorized verifier (owner only)
- `remove-verifier(principal)` - Remove verifier (owner only)

**Read-Only Functions:**
- `get-user-info(user)` - Retrieve user profile data
- `get-compost-entry(user, entry-id)` - Get specific entry details
- `get-user-stats(user)` - Fetch aggregated user statistics
- `get-user-frequency-score(user)` - Calculate participation rate
- `is-registered(user)` - Check registration status
- `is-verifier(user)` - Check verifier authorization

### 2. reward-issuer.clar (304 lines)

A fungible token system for rewarding composting efforts and enabling service redemption:

**Token Details:**
- Name: "Compost Reward Token"
- Symbol: "CRT"
- Decimals: 6
- Reward Rate: 10 tokens per kilogram of compost
- Quality Bonus: 1.5x multiplier for quality scores ≥ 80

**Core Functionality:**
- Automatic token minting based on compost volume
- Quality-based reward multipliers
- Municipal service catalog management
- Token redemption for services
- Double-claim prevention
- Service redemption history

**Public Functions:**
- `claim-rewards(weight, quality-score, entry-id)` - Mint tokens for compost entry
- `redeem-for-service(service-id, token-amount)` - Redeem tokens for a service
- `create-service(name, cost, description)` - Create new service (owner only)
- `update-service-status(service-id, active)` - Enable/disable service (owner only)
- `update-service-cost(service-id, new-cost)` - Update service pricing (owner only)
- `transfer(amount, sender, recipient)` - Transfer tokens between users

**Read-Only Functions:**
- `get-balance(account)` - Check token balance
- `get-total-supply()` - Get total token supply
- `calculate-reward(weight, quality-score)` - Preview reward amount
- `get-user-rewards(user)` - Fetch user reward statistics
- `get-service(service-id)` - Get service details
- `has-claimed-entry(user, entry-id)` - Check if entry was claimed

## Technical Implementation

### Security Features

1. **Access Control**
   - Contract owner privileges for administrative functions
   - Authorized verifier system for quality assurance
   - Sender verification for token transfers

2. **Anti-Abuse Mechanisms**
   - Double-claim prevention via claimed-entries map
   - Minimum weight thresholds
   - Quality score validation
   - Service activation controls

3. **Data Validation**
   - Weight minimum enforcement (≥ 100g)
   - Quality score bounds (0-100)
   - Service cost validation (> 0)
   - Balance checks before redemption

### Data Structures

**compost-logger.clar:**
- User profiles with registration tracking
- Individual compost entry records
- Verifier authorization mapping
- Entry counters per user

**reward-issuer.clar:**
- Fungible token implementation (SIP-010 compatible)
- User reward tracking with claim history
- Municipal service catalog
- Redemption history and counters

### State Management

Both contracts maintain comprehensive state:
- User-specific data (profiles, balances, history)
- Global statistics (totals, counters)
- Authorization mappings (verifiers, ownership)
- Service catalog (active offerings)

## Testing

All contracts pass Clarity syntax validation:
```
✔ 2 contracts checked
```

## Integration Flow

1. **User Registration**: User calls `register-user()` in compost-logger
2. **Log Composting**: User submits weight and quality via `log-compost()`
3. **Verification**: Authorized verifier confirms entry quality
4. **Claim Rewards**: User calls `claim-rewards()` to mint tokens
5. **Service Creation**: Municipality creates redeemable services
6. **Token Redemption**: User redeems tokens via `redeem-for-service()`

## Benefits

### Environmental Impact
- Incentivizes household composting adoption
- Reduces organic waste in landfills
- Provides measurable sustainability metrics
- Tracks community-wide environmental progress

### Municipality Benefits
- Automated reward distribution
- Transparent tracking of program effectiveness
- Reduced waste management costs
- Data-driven policy insights

### User Benefits
- Tangible rewards for eco-friendly behavior
- Access to municipal services at discounted rates
- Transparent tracking of personal impact
- Transferable token economy

## Code Quality

- **Clean Clarity Syntax**: All functions follow Clarity best practices
- **Comprehensive Error Handling**: 14 unique error codes across both contracts
- **Documentation**: Inline comments explaining complex logic
- **Modularity**: Clear separation between logging and reward systems
- **Extensibility**: Easy to add new services and features

## Future Enhancements

Potential additions for future iterations:
- Cross-contract integration for automated claiming
- Tiered reward multipliers based on consistency
- Community challenges and leaderboards
- Integration with IoT weight sensors
- Multi-municipality token compatibility

## Configuration Files Updated

- `Clarinet.toml` - Added both contract definitions
- Test files generated for both contracts
- Project structure follows Clarinet conventions

## Lines of Code

- compost-logger.clar: **239 lines**
- reward-issuer.clar: **304 lines**
- **Total: 543 lines** of production Clarity code

## Verification

Run the following to verify:
```bash
clarinet check
```

Expected output:
```
✔ 2 contracts checked
```
