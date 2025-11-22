# Sovereign - Bitcoin-Backed Autonomous Governance Framework

Sovereign is a decentralized governance framework built on Stacks that enables Bitcoin-backed communities to submit resolutions, vote on collective decisions, and manage community treasuries through transparent, immutable mechanisms secured by Bitcoin's settlement layer.

## Overview

Sovereign leverages Stacks' Bitcoin-native architecture to create trustless governance infrastructure for autonomous communities. Members deposit STX tokens to participate in voting, submit resolutions for community action, and collectively determine the direction of community initiatives—all secured by Bitcoin finality.

## Features

**Stake-Based Governance Participation**: Members deposit STX tokens to gain voting power proportional to their stake. One token equals one vote on resolutions.

**Community Resolution System**: Community members with sufficient stake (1M microSTX minimum) can submit resolutions with comprehensive details and categorization for community action.

**Time-Bounded Voting**: Each resolution runs for approximately 7 days (~1008 blocks). Members vote "affirm" or "negate" using their staked tokens. Results determined by majority consensus.

**Permanent Governance Records**: All resolutions, votes, and outcomes immutably recorded on the Stacks blockchain, ensuring transparency and preventing vote manipulation.

**Autonomous Treasury Management**: Community treasury holds and distributes funds based on adopted resolutions, with all transactions permanently recorded on-chain.

**Flexible Stake Control**: Members maintain full control over their governance stake, able to deposit and withdraw tokens as needed.

## Contract Functions

### Public Functions

`submit-resolution (subject details category)` - Submit a new community resolution for voting. Requires minimum stake threshold.

`deposit-governance-stake (amount)` - Deposit STX tokens to gain voting power and governance participation rights.

`cast-resolution-vote (resolution-id position)` - Cast a vote ("affirm" or "negate") on an active resolution.

`conclude-resolution-voting (resolution-id)` - Tally votes and determine resolution outcome after voting period expires.

`withdraw-governance-stake (amount)` - Withdraw staked STX tokens from governance participation.

### Read-Only Functions

`query-resolution (resolution-id)` - Retrieve resolution details and vote totals.

`query-voter-activity (resolution-id voter)` - Check voter's position and stake contribution on a resolution.

`query-member-holdings (member)` - View member's staked tokens and participation history.

`query-total-staked-tokens` - View total STX tokens staked in community governance.

`query-resolution-count` - View total number of resolutions submitted.

## Getting Started

### Installation

1. Clone the repository:
```bash
git clone https://github.com/ChylynusIG/sovereign.git
cd sovereign
```

2. Install Stacks CLI:
```bash
brew install stacks-cli
```

3. Deploy the contract to Stacks testnet or mainnet.

### Basic Usage

**Step 1: Deposit Governance Stake**
```
(contract-call? .sovereign deposit-governance-stake u1000000)
```

**Step 2: Submit a Resolution**
```
(contract-call? .sovereign submit-resolution 
  "Community Development Fund" 
  "Allocate 500 STX from treasury to fund community development initiatives" 
  "allocation")
```

**Step 3: Vote on Resolution**
```
(contract-call? .sovereign cast-resolution-vote u0 "affirm")
```

**Step 4: Conclude Voting**
```
(contract-call? .sovereign conclude-resolution-voting u0)
```

## Architecture

**Smart Contract Foundation**: Governance logic implemented in Clarity, enabling trustless resolution and voting mechanisms.

**Bitcoin Settlement Layer**: All governance decisions finalized on Stacks with Bitcoin-backed cryptographic assurance.

**Transparent Ledger**: Resolutions, votes, and stake records permanently stored on-chain for complete auditability.

**Modular Components**: Clean separation of voting, treasury, and stake management concerns.

## Security Considerations

**Economic Barriers to Spam**: Minimum stake requirement prevents frivolous resolutions and spam governance.

**Immutable Voting Windows**: Fixed voting periods prevent manipulation or surprise voting attempts.

**Complete Audit Trail**: All governance decisions permanently recorded, enabling full transparency and accountability.

**Verified Participation**: Only members with staked tokens can vote or submit resolutions.

**Duplicate Vote Prevention**: Vote tracking prevents members from voting multiple times on single resolutions.

## Resolution Categories

**allocation**: Community fund distribution and budget allocation decisions

**governance-rule**: Governance parameter updates and procedural changes

**system-enhancement**: Community system improvements and feature additions

## Roadmap

- Vote delegation and community representative systems
- Multi-signature treasury controls for high-value operations
- Automated budget planning and resource allocation
- Bitcoin DeFi ecosystem integrations
- Community governance portal and voting interface
- Advanced voting mechanisms (weighted voting, quadratic voting)

## Contributing

Contributions welcome! Submit issues and pull requests to enhance Sovereign.
