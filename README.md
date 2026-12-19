
🇭🇺 Hungarian version available here:
> [Rendszerarchitektúra – Áttekintés](README_HU.md)

# Introduction

I started this project out of a conviction that blockchain and NFT technologies are widely misunderstood and increasingly reinterpreted in ways that obscure their fundamental capabilities and potential.

Rather than treating blockchain as merely a financial infrastructure, or NFTs as speculative digital products, I believe their most meaningful application may lie in their ability to establish a shared, verifiable and independently enforceable foundation for ownership, provenance and rules.

The primary motivation behind this project is to demonstrate, through a practical example, how genuine communities of shared value can emerge organically through participation, supported by the data-authentication capabilities of blockchain technology.

What would it mean to create a game in which its assets are not products assigned a market price, but objects whose value emerges from the recognition and appreciation of the player community? Where items can only be created or acquired through participation in the game itself, and where ownership is not merely an entry in a privately controlled database, but a genuine, verifiable and enforceable form of property.

This raises a more fundamental question:

*What if a game did not simply offer entertainment, but created an environment in which participants could create real, verifiable and enforceable value for one another?*

This is the idea behind Power of Truth.

The blockchain is not intended to manufacture value, nor to dictate what participants should consider valuable. Its role is to provide a common, independently verifiable foundation upon which the community can establish its own relationships of value, ownership and exchange.

The smart contracts described in this documentation are the on-chain foundation of this experiment. Their purpose is to make ownership, provenance and the rules governing digital assets transparent, verifiable and enforceable, independently of the game operator's internal systems.

The ultimate goal is not to prove that blockchain can make digital objects tradable, but to demonstrate that it can help make the value created through human participation real, persistent and mutually recognizable.

# System Architecture Overview

This document describes the high-level architecture and core design principles of the system. The goal is to ensure **deterministic, auditable, and version-controlled gameplay**, where on-chain and off-chain components are strictly aligned through shared, verifiable rules.

---

## Core Architecture

The system consists of **five clearly separated main components**, each with a well-defined responsibility.

### 1. Versioned Content Database

A version-controlled public data source that defines the **rules and content of the system**.

* Ensures **verifiable and auditable expansion** of game rules and content
* Every content change is versioned and immutable once published
* Serves as the single source of truth for gameplay rules

This database is designed to allow the system to evolve **without breaking historical determinism**.

---

### 2. On-Chain State Management (Contracts)

Smart contracts are responsible for **all on-chain state transitions**, based exclusively on the **currently active content version**.

* No hardcoded game logic beyond minimal validation
* All behavior is derived from versioned content
* Guarantees that on-chain outcomes are reproducible and rule-bound

---

### 3. Versioned Rule Interpreter (Off-Chain)

A version-controlled off-chain codebase that interprets gameplay actions according to the **active content version**.

* Acts as a deterministic rule interpreter
* Supervises off-chain gameplay flows
* Ensures that all player actions conform to the same rule set used on-chain

This component bridges real-time gameplay with on-chain determinism.

---

### 4. Public Gameplay Action Database

A public, append-only database storing **validated gameplay actions**.

* Every action is validated by the rule interpreter
* Strict access and modification controls
* Enables full replay, audit, and verification of any game session

This database represents the **public history of gameplay**.

---

### 5. Authorized Transaction Endpoint

An authorization layer responsible for validating **reward claims and external constraints**.

* Verifies reward eligibility based on the public gameplay database
* Controls authorized reward-claim transactions
* Validates external data such as:

  * Avatar names
  * Community guideline compliance

Only players with **provably valid gameplay outcomes** can claim rewards.

---

## GameContent Contract (Core Component)

The **GameContent contract** is the most critical element of the entire system.

Its purpose is to make **all game rules and content publicly verifiable, versioned, and extensible**.

### Responsibilities

* Stores the **currently active content snapshot** (only data required for on-chain validation)
* Maintains **hash-based versioning** of content
* Provides a foundation for future **audit code versioning**

For efficiency reasons, the contract does **not store the full content**, only the subset that directly affects on-chain behavior.

---

### Audit Codebase (Future Phase)

A planned audit codebase will be introduced with **hash-based version tracking**, referenced by the GameContent contract.

* Acts as a reducer over gameplay actions
* Validates actions based on:

  * Active content version
  * NFTs owned by participants in the given game
* Supervises off-chain gameplay deterministically

The resulting action log is stored in the public gameplay database.

---

## Reward Eligibility and Claims

* Game winners earn the **right to claim rewards** through valid gameplay
* Rewards are claimed via **authorized on-chain transactions**
* Eligibility is derived exclusively from validated gameplay history

There is no discretionary reward distribution.

---

## Asset Generation Sources

NFTs and tokens generated by the system originate from multiple sources (beyond loot chests):

### 1. Failed Upgrades

* Special resources may be generated as a result of unsuccessful upgrade attempts
* Failure is treated as a meaningful, rule-defined outcome

---

### 2. NPC-Based Trading (GameNPC Contract)

* Dynamically rotating NPCs with limited supply
* Fully on-chain supervised trading logic
* NPC availability and offers are rule-defined and time-dependent

---

### 3. Player Marketplace (GameMarket Contract)

* Peer-to-peer trading between players
* Supports:

  * Utility token
  * Flow token
* Backed by an external indexed database for efficient discovery

The marketplace remains **non-custodial** and rule-driven.

---

## NFT Model

The system defines **three NFT types**, all implementing a shared interface.

* `category` and `type` fields determine internal structure and behavior
* NFT behavior is defined in a **public, versioned content database**

### NFT Types

#### BaseNFT

* Resources required for upgrades and crafting

#### MetaNFT

* Upgradeable NFTs with distinct roles and functions
* Core gameplay assets

#### PackNFT

* NFTs that enable storage, grouping, and batch operations
* Designed to simplify inventory management and trading

---

## Design Principles

* Determinism over convenience
* Verifiability over trust
* Versioned evolution instead of mutable rules
* Clear separation between authority, validation, and execution

This architecture ensures that **every meaningful game outcome can be independently verified**, both on-chain and off-chain.
