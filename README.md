# Multi-Asset NFT use case: a Music Album(Songs, Cover Art, Music Video) as an NFT

## 🔗Deployment
- arb sepolia deployment: https://sepolia.arbiscan.io/address/0x08e972423788744b74b9c7fb0f9596b59487221d

---
> An ERC721-based NFT contract representing a full music album composed of multiple on-chain registered songs (audio, video, and cover art), with built-in royalty support to demonstrates real-world use cases of bundling multiple digital assets into a single token such as music albums(Song Audio, Cover Art Image, Music Video)

---

## 📌 Problem Statement

Traditional NFTs usually represent a single digital asset.  
Music albums, however, consist of multiple distinct media files (songs, covers, videos).

Creators need:
- a way to mint an **entire album as a single NFT**
- while still keeping **structured metadata per song**
- and enforcing **royalties on secondary sales**

---

## Stack Used

This project showcases practical experience with advanced NFT and Solidity design patterns, including:

- **ERC721** – NFT minting, ownership, and transfer logic  
- **ERC2981, ERC721AC (Royalties)** – on-chain royalty enforcement through limit break standard 
- **Multi-asset NFTs(ERC5773)** – single NFT representing multiple media assets (songs)  
- **Access control (Ownable pattern)**  
- **Payable minting logic**  
- **Custom metadata registry**  
- **Event-driven architecture**  
- **Gas-safe Solidity patterns**  
- **Composable NFT design for music and media**

---

## 💡 Solution Overview

This contract introduces a specialized ERC721 NFT where:

- Each token represents a full music album  
- Songs are registered on-chain with:
  - title  
  - cover image URI  
  - audio URI  
  - video URI  
- When an album NFT is minted, it automatically includes a predefined set of songs  
- Royalties are enforced using ERC2981-compatible logic through limit break standard or RMRK standard

This enables:
- album-level ownership  
- structured song metadata  
- transparent royalty distribution  

---

## ☁️ IPFS Asset Preparation Guide

Before deploying, your media must be available on IPFS.

### 1. Organize Files
Prepare your folder structure locally:
```text
assets/
├── album_cover.png
├── track1.mp3
├── track1_video.mp4
└── collection_metadata.json
```

### 2. Upload to IPFS
Use a provider like **Pinata** or **Lighthouse**:
1. Upload the `assets/` folder to get a **Folder CID**.
2. Reference your assets as: `ipfs://[FOLDER_CID]/track1.mp3`.
3. Create your `collection_metadata.json`:
```json
{
  "name": "Salif Keita - Moffou",
  "description": "Exclusive album NFT",
  "image": "ipfs://[CID]/album_cover.png",
  "external_url": "https://yoursite.com"
}
```
