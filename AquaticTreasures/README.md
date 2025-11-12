# Aquatic Treasures

**A deep-sea exploration NFT system on the Stacks blockchain**

## Overview

Aquatic Treasures is an oceanic-themed NFT smart contract that enables users to discover, collect, and trade marine treasures from the depths of the digital ocean. Each treasure is a unique, non-fungible token representing rare finds from coral reefs, ocean currents, and underwater expeditions.

## Key Features

### 🏴‍☠️ Treasure Discovery
- **Sovereign Discovery**: Ocean sovereign can discover treasures for any recipient
- **Public Discovery**: Marine explorers can discover their own treasures
- **Expedition Mode**: Batch discover up to 10 treasures in a single diving expedition

### 🗺️ Treasure Properties
Each marine treasure contains:
- **Inscription**: Unique marker identifying the treasure
- **Reef**: The coral reef or underwater location where found
- **Current**: The ocean current or water system
- **Artifacts**: Additional maritime items and characteristics

### 🛡️ Protection Features
- **Treasure Barrier**: Protect treasures from unauthorized navigation (transfer)
- **Custodian System**: Delegate treasure management to trusted divers
- **Voyage Permissions**: Grant blanket permissions to exploration partners

### 💎 Oceanic Marketplace
- List treasures for trade with custom pricing
- 5% levy on all transactions (configurable up to 20%)
- Automatic payment distribution to treasure vault and keepers
- Delist treasures at any time

### ⚓ Advanced Functions
- **Navigate Treasures**: Transfer ownership between keepers
- **Safe Navigate**: Include voyage logs for transaction tracking
- **Submerge Treasures**: Permanently return treasures to the depths
- **Barrier Management**: Enable/disable treasure protection

## Smart Contract Functions

### For Treasure Keepers

```clarity
;; Discover your own treasure (requires marine explorer status or zero pearl cost)
(public-discover-treasure inscription reef current artifacts)

;; Navigate a treasure to another keeper
(navigate-treasure treasure-id sender recipient)

;; List treasure on the marketplace
(list-treasure-for-trade treasure-id price)

;; Acquire a treasure from the marketplace
(acquire-treasure treasure-id)

;; Activate barrier protection
(activate-barrier treasure-id)

;; Submerge a treasure
(submerge-treasure treasure-id)
```

### For Ocean Sovereign

```clarity
;; Discover treasure for any recipient
(discover-treasure recipient inscription reef current artifacts)

;; Discover multiple treasures (expedition)
(discover-expedition recipient count base-inscription reef current)

;; Manage marine explorers
(add-marine-explorer user)
(batch-add-marine-explorers users)

;; Set pearl cost for discoveries
(set-pearl-cost new-cost)

;; Configure levy rate
(set-levy-rate new-rate)

;; Tide controls
(calm-tides)
(stir-tides)
```

### Read-Only Functions

```clarity
;; Get treasure information
(get-treasure-archives treasure-id)
(get-treasure-keeper treasure-id)
(get-treasure-valuation treasure-id)

;; Check caches and status
(treasure-balance-of keeper)
(total-treasures-discovered)
(is-treasure-barrier-active treasure-id)

;; Get system configuration
(get-fleet-capacity)
(get-pearl-cost)
(get-levy-info)
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-sovereign-only | Action restricted to ocean sovereign |
| u101 | err-not-treasure-keeper | User doesn't keep the treasure |
| u102 | err-treasure-not-found | Treasure doesn't exist |
| u103 | err-depths-sealed | Ocean depths metadata is permanently locked |
| u104 | err-fleet-capacity-reached | Maximum treasures discovered |
| u105 | err-expedition-limit-exceeded | Too many treasures in expedition |
| u106 | err-tides-dormant | Tides are calm (system offline) |
| u107 | err-invalid-levy-rate | Levy rate exceeds maximum |
| u108 | err-treasure-found | Treasure already exists |
| u109 | err-insufficient-pearls | Not enough STX for discovery |
| u110 | err-voyage-blocked | Treasure barrier is active |

## Configuration

### Default Settings
- **Fleet Capacity**: 10,000 treasures
- **Levy Rate**: 5% (500 basis points)
- **Pearl Cost**: 0 microSTX (free discoveries)
- **Tides**: Active
- **Depths**: Unsealed (metadata can be updated)

### Levy System
The contract implements a marketplace levy system:
- Default: 5% of trade price
- Configurable: 0% to 20%
- Distributed to treasure vault
- Remaining amount sent to treasure keeper

## Security Considerations

1. **Barrier Protection**: Treasures with active barriers cannot be navigated or submerged
2. **Tide Control**: Sovereign can calm all operations
3. **Depths Sealing**: Metadata can be permanently locked
4. **Custodian System**: Delegate management without transferring ownership
5. **Emergency Withdrawal**: Sovereign can extract contract balance

## Maritime Terminology

- **Discovery**: Finding new treasures (minting)
- **Navigation**: Transferring treasures between keepers
- **Submerging**: Permanently returning treasures to the depths (burning)
- **Reef**: Category or location of treasure
- **Current**: Water system or ocean region
- **Marine Explorer**: Authorized user who can discover treasures
- **Custodian**: Delegated manager of specific treasures
- **Cache**: Total count of treasures kept
- **Voyage**: Transfer transaction
- **Tides**: System activity status

## Use Cases

- **Digital Ocean Art**: Collect underwater-themed NFTs
- **Marine Gaming**: Use treasures as in-game collectibles
- **Conservation Tokens**: Represent ocean preservation efforts
- **Diving Certifications**: Achievement and skill badges
- **Maritime History**: Historical shipwreck artifacts
- **Oceanographic Data**: Research findings and discoveries
- **Virtual Diving**: Immersive underwater experiences

## Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Development

Built with Clarity smart contract language for the Stacks blockchain.

### Requirements
- Stacks blockchain node
- Clarity CLI
- Clarinet for testing

### Testing
```bash
clarinet test
clarinet check
```

## Exploration Workflow

### Discovery Process
1. Spend pearls (if required)
2. Inscribe treasure marker
3. Record reef location
4. Note ocean current
5. Catalog artifacts
6. Mint treasure NFT

### Navigation Process
1. Verify keeper authorization
2. Check barrier status
3. Update cache records
4. Transfer treasure ownership

### Trading Process
1. List treasure with valuation
2. Calculate levy fee
3. Process payments
4. Complete navigation

## Ocean Lore

Aquatic Treasures draws from maritime mythology:
- **Pearls**: Currency of the deep
- **Reefs**: Underwater kingdoms
- **Currents**: Pathways through the ocean
- **Barriers**: Protective coral walls
- **Tides**: Rhythm of the sea
- **Depths**: The mysterious abyss
- **Fleet**: Collection of discovered treasures
