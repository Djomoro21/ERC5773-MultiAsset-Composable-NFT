//SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {
    RMRKMultiAssetLazyMintNative
} from "@rmrk-team/evm-contracts/contracts/implementations/lazyMintNative/RMRKMultiAssetLazyMintNative.sol";
// import {
//     RMRKAbstractMultiAsset
// } from "@rmrk-team/evm-contracts/contracts/implementations/abstract/RMRKAbstractMultiAsset.sol";

contract AlbumMoffou5773 is RMRKMultiAssetLazyMintNative {
    // songId => assetIds (cover, audio, video)
    struct SongAssets {
        uint64 coverAssetId;
        uint64 audioAssetId;
        uint64 videoAssetId;
        bool exists;
    }

    uint256 public constant TOTAL_SONGS = 7;

    mapping(uint256 => SongAssets) public songs;

    constructor(
        string memory collectionMetadata,
        uint256 maxSupply,
        address royaltyRecipient,
        uint16 royaltyPercentageBps,
        uint256 pricePerMint
    )
        RMRKMultiAssetLazyMintNative(
            "Salif Keita - Moffou",
            "MOFFOU",
            collectionMetadata,
            "",
            InitData({
                royaltyRecipient: royaltyRecipient,
                royaltyPercentageBps: royaltyPercentageBps,
                maxSupply: maxSupply,
                pricePerMint: pricePerMint
            })
        )
    {}

    // =======================
    // SONG ASSET REGISTRATION
    // =======================

    function registerSongAssets(
        uint256 songId,
        string memory coverMetadataURI,
        string memory audioMetadataURI,
        string memory videoMetadataURI
    ) external onlyOwner {
        require(songId > 0 && songId <= TOTAL_SONGS, "Invalid song");

        uint64 coverAssetId = uint64(
            uint256(keccak256(abi.encode(songId, "COVER")))
        );
        uint64 audioAssetId = uint64(
            uint256(keccak256(abi.encode(songId, "AUDIO")))
        );
        uint64 videoAssetId = uint64(
            uint256(keccak256(abi.encode(songId, "VIDEO")))
        );

        _addAssetEntry(coverAssetId, coverMetadataURI);
        _addAssetEntry(audioAssetId, audioMetadataURI);
        _addAssetEntry(videoAssetId, videoMetadataURI);

        songs[songId] = SongAssets({
            coverAssetId: coverAssetId,
            audioAssetId: audioAssetId,
            videoAssetId: videoAssetId,
            exists: true
        });
    }

    // =======================
    // MINT ALBUM NFT
    // =======================

    function mintAlbum(address to) external onlyOwner {
        _mint(to, 1); // mint 1 album NFT
        uint256 tokenId = totalSupply(); // get last minted tokenId

        // Attach all song assets to the album NFT
        for (uint256 songId = 1; songId <= TOTAL_SONGS; songId++) {
            require(songs[songId].exists, "Song not registered");

            _addAssetToToken(tokenId, songs[songId].coverAssetId, 0);
            _addAssetToToken(tokenId, songs[songId].audioAssetId, 0);
            _addAssetToToken(tokenId, songs[songId].videoAssetId, 0);

            _acceptAsset(tokenId, songs[songId].coverAssetId, 0);
            _acceptAsset(tokenId, songs[songId].audioAssetId, 0);
            _acceptAsset(tokenId, songs[songId].videoAssetId, 0);
        }
    }
}
