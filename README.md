# Composting Reward Program

## Overview

The Composting Reward Program is a blockchain-based incentive system designed to encourage and reward household composting activities. By leveraging the Stacks blockchain and Clarity smart contracts, this program provides a transparent, verifiable, and automated way to track composting efforts and distribute rewards.

## Purpose

This system aims to:
- **Incentivize sustainable waste management** by rewarding households that actively compost organic waste
- **Provide transparent tracking** of composting activities with immutable blockchain records
- **Enable municipal integration** where earned tokens can be redeemed for local government services
- **Promote environmental responsibility** through gamification and tangible rewards

## System Architecture

The program consists of two core smart contracts:

### 1. Compost Logger Contract (`compost-logger`)

This contract handles the recording and verification of composting activities:

- **Weight Tracking**: Records the weight of compost deposited by each household
- **Frequency Monitoring**: Tracks how often households contribute compost
- **Quality Verification**: Implements a verification system to ensure compost meets quality standards
- **Historical Records**: Maintains a complete history of all composting activities per user

### 2. Reward Issuer Contract (`reward-issuer`)

This contract manages the token economy and redemption system:

- **Token Minting**: Automatically issues reward tokens based on verified compost volume
- **Volume-Based Rewards**: Calculates rewards proportional to the amount and quality of compost
- **Redemption System**: Allows users to redeem earned tokens for municipal services
- **Service Integration**: Provides mechanisms for municipalities to honor token redemptions

## How It Works

1. **Registration**: Households register with the system through the compost-logger contract
2. **Logging Activity**: Users submit compost weight and receive verification
3. **Quality Check**: Submissions undergo quality verification before being recorded
4. **Reward Calculation**: The reward-issuer contract calculates tokens based on verified volume
5. **Token Distribution**: Reward tokens are automatically minted to the user's account
6. **Redemption**: Users can redeem tokens for municipal services such as waste collection discounts, park passes, or utility credits

## Technical Details

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Token Standard**: Fungible tokens for rewards
- **Data Storage**: On-chain storage for all composting records and token balances

## Benefits

### For Households
- Earn tangible rewards for environmentally friendly behavior
- Reduce waste disposal costs
- Access to municipal services through token redemption
- Transparent tracking of environmental impact

### For Municipalities
- Reduce landfill waste volumes
- Promote sustainable practices among residents
- Automated reward distribution without manual intervention
- Data-driven insights into community composting trends

### For the Environment
- Decreased organic waste in landfills
- Reduced methane emissions from waste decomposition
- Increased composting adoption rates
- Community-wide sustainability awareness

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testnet/mainnet deployment
- Node.js and npm for development tools

### Installation

```bash
# Clone the repository
git clone https://github.com/roseymoses882-ctrl/Composting-Reward-Program.git

# Navigate to project directory
cd Composting-Reward-Program

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Check all contracts
clarinet check

# Start local testnet
clarinet integrate
```

## Contract Interactions

### Logging Compost
```clarity
(contract-call? .compost-logger log-compost weight quality-score)
```

### Claiming Rewards
```clarity
(contract-call? .reward-issuer claim-rewards)
```

### Redeeming Tokens
```clarity
(contract-call? .reward-issuer redeem-for-service service-id token-amount)
```

## Security Considerations

- All composting data is verified before rewards are issued
- Smart contracts are immutable once deployed
- Token minting is strictly controlled by verified compost submissions
- Access controls prevent unauthorized modifications

## Future Enhancements

- Mobile app integration for easier submissions
- IoT sensor integration for automated weight tracking
- Community leaderboards and challenges
- Expanded redemption options with local businesses
- Cross-municipality token compatibility

## Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Make your changes and test thoroughly
4. Submit a pull request with a clear description

## License

This project is open source and available under the MIT License.

## Contact

For questions, issues, or suggestions:
- GitHub Issues: [Report an issue](https://github.com/roseymoses882-ctrl/Composting-Reward-Program/issues)
- GitHub Discussions: [Join the conversation](https://github.com/roseymoses882-ctrl/Composting-Reward-Program/discussions)

## Acknowledgments

Built with Clarity and the Stacks blockchain to promote sustainable living and environmental stewardship in communities worldwide.
