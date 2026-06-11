# 🌊 NexusStream

**A Milestone-Locked Freelance Escrow & Real-Time Streaming Protocol**

![Live App](https://img.shields.io/badge/Live_App-Online-success?style=for-the-badge)
![Smart Contracts](https://img.shields.io/badge/Smart_Contracts-Solidity-363636?style=for-the-badge&logo=solidity)
![Tests](https://img.shields.io/badge/Tests-Passing-brightgreen?style=for-the-badge)

NexusStream is a gas-optimized Web3 protocol where clients deposit funds that **stream per second** to developers. Funds only unlock while milestones are active, and clients retain the ability to pause streams on missed deadlines.

**🌐 Live DApp:** [YOUR_VERCEL_LINK_HERE](https://your-vercel-link.vercel.app)  
**📜 Contract (Sepolia):** [`0x1d0A3B3175a9a399D7Dc28Ea656EA2d5E3483EF8`](https://sepolia.etherscan.io/address/0x1d0A3B3175a9a399D7Dc28Ea656EA2d5E3483EF8)

---

## 🛠️ Tech Stack
* **Smart Contracts:** Solidity ^0.8.20, Foundry
* **Frontend:** Next.js 16 (App Router), Tailwind CSS, Glassmorphism UI
* **Web3 Integration:** Wagmi v2, Viem, RainbowKit

---

## 🧪 Rigorous Testing (Foundry)
The smart contracts were built with a security-first mindset, utilizing Foundry for unit, integration, and fuzz testing. Time-based mechanics were tested using `vm.warp` cheatcodes.

```text
Ran 3 tests for test/NexusStream.t.sol:NexusStreamTest
[PASS] test_BalanceOfAndWithdraw() (gas: 274124)
[PASS] test_CreateStream() (gas: 240551)
[PASS] test_PauseAndResume() (gas: 247876)
Suite result: ok. 3 passed; 0 failed; 0 skipped;
















