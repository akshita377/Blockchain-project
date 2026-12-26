# DecentraBid — Blockchain Auction Marketplace

A single Solidity-based project that brings together the three supplied blockchain practicals:

1. **Ethereum decentralized marketplace (Practice 2):** owners list items, buyers place offers, and owners accept or reject offers.
2. **Private blockchain (Practice 3):** a sample `params.dat` configuration and deployment notes are included for a permissioned/private-chain setup.
3. **Car auction business network (Practice 4):** auctioneer and member roles, vehicle listings, offers, and auction completion are represented in the smart contract.

The three practicals use different platforms in their original instructions (Ethereum/Ganache, MultiChain, and Hyperledger Composer). This repository provides one cohesive Solidity application, rather than pretending those platforms are interchangeable. The private-chain configuration is a reference template; the Solidity app runs on an EVM-compatible local/test network.

## Main features

- Register marketplace members and an auctioneer.
- List a vehicle/item with a unique VIN or item identifier.
- Allow buyers to submit offers.
- Owner can accept or reject an offer.
- Track listing states: `Available`, `OfferPlaced`, `Accepted`, `Cancelled`.
- Record highest offer and offer history on-chain.
- Complete an auction and transfer the recorded ownership in the contract.
- Read listing and offer information from the browser UI.

## Project structure

```text
Blockchain_Auction_Marketplace/
├── contracts/
│   └── DecentraBid.sol
├── scripts/
│   └── deploy.js
├── test/
│   └── DecentraBid.js
├── frontend/
│   ├── index.html
│   ├── style.css
│   └── app.js
├── private-chain/
│   ├── params.dat
│   └── README.md
├── hardhat.config.js
├── package.json
├── .gitignore
└── README.md
```

## Requirements

- Node.js (LTS)
- MetaMask browser extension (for browser interaction)
- A local EVM network such as Hardhat Network or Ganache

## Setup

```bash
npm install
```

Start a local Hardhat node in terminal 1:

```bash
npm run node
```

Deploy in terminal 2:

```bash
npm run deploy:local
```

Run tests:

```bash
npm test
```

Serve the frontend from the project root (for example, with the VS Code Live Server extension) and open `frontend/index.html`. Connect MetaMask to the local network and import one of the development accounts printed by the local node. Never use a real wallet's recovery phrase or real funds for coursework.

After deployment, copy the deployed contract address into `frontend/app.js` at `CONTRACT_ADDRESS`, and paste the ABI from `artifacts/contracts/DecentraBid.sol/DecentraBid.json` into `CONTRACT_ABI` (the file includes a clear placeholder).

## Smart contract workflow

1. An auctioneer/member registers.
2. A seller lists a vehicle/item with a title, description, VIN/item code and starting price.
3. A buyer submits an offer greater than the current highest offer.
4. The seller accepts an offer, or rejects it and returns the listing to `Available`.
5. The seller finalizes the accepted offer; the contract records the buyer as the new owner and marks the listing `Accepted`.

## Notes on the supplied practicals

- Practice 2's owner/buyer offer lifecycle is implemented in `DecentraBid.sol`.
- Practice 3's private-chain settings are documented in `private-chain/params.dat`. Actual MultiChain creation, peer permissions and asset transfers must be performed in a MultiChain installation; they are not executed by the EVM contract.
- Practice 4's Auctioneer, Member, Vehicle and VehicleListing concepts are represented by role registration and vehicle listing/offer functions. Hyperledger Composer itself is a separate platform and is not required to run this Solidity implementation.

## Important

This is an educational demonstration. It is not audited and should not be used to hold real money or valuable assets.
