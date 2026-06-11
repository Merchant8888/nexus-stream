# NexusStream 🌊

**Milestone-Locked Freelance Escrow & Real-Time Streaming Protocol**

A gas-optimized Web3 protocol where clients deposit funds that **stream per second** to developers — only while milestones are active. Client can pause streams on missed deadlines.

Live on **Sepolia Testnet**.

## Features
- Real-time per-second streaming with lazy evaluation (`block.timestamp`)
- Milestone tracking system
- Client pause/resume control
- Pull-based withdrawals (reentrancy-safe with CEI pattern)
- Unique `bytes32` streamId via `keccak256`
- Full test coverage (unit + time warp + fuzz)

## Deployed Contract

**Network:** Sepolia Testnet  
**Address:** `0x1d0A3B3175a9a399D7Dc28Ea656EA2d5E3483EF8`

[View on Sepolia Etherscan](https://sepolia.etherscan.io/address/0x1d0A3B3175a9a399D7Dc28Ea656EA2d5E3483EF8)

## Tech Stack
- **Smart Contracts**: Solidity ^0.8.20 + Foundry
- **Testing**: Forge (unit, integration, fuzz)
- **Security**: Custom errors, CEI pattern, keystore wallet management

## Quick Start

















