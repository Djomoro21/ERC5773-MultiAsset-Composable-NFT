// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

import {
    ERC721AC
} from "@limitbreak/creator-token-standards/src/erc721c/ERC721AC.sol";
import {
    BasicRoyalties
} from "@limitbreak/creator-token-standards/src/programmable-royalties/BasicRoyalties.sol";
import {
    OwnableBasic
} from "@limitbreak/creator-token-standards/src/access/OwnableBasic.sol";
import {ERC2981} from "@openzeppelin/contracts/token/common/ERC2981.sol";

/**
 * @title Album NFT
 * @notice A specialized NFT contract for Music Albums, using custom multi-asset logic for songs.
 */
contract AlbumNFT is ERC721AC, OwnableBasic, BasicRoyalties {
    struct Song {
        string title;
        string coverURI;
        string audioURI;
        string videoURI;
        bool exists;
    }

    uint256 public constant TOTAL_SONGS_PER_ALBUM = 7;
    uint256 private _nextAlbumTokenId;
    uint256 private _pricePerMint;
    string private _collectionMetadata;

    // songId => Song metadata
    mapping(uint256 => Song) private _songs;

    // tokenId => list of songIds included in this album NFT
    mapping(uint256 => uint256[]) private _albumSongs;

    // Events
    event SongRegistered(uint256 indexed songId, string title);
    event SongAddedToAlbum(uint256 indexed tokenId, uint256 indexed songId);

    constructor(
        string memory collectionMetadata,
        uint256 pricePerMint,
        address royaltyRecipient,
        uint16 royaltyPercentageBps
    )
        ERC721AC("Salif Keita - Moffou", "MOFFOU")
        OwnableBasic(msg.sender)
        BasicRoyalties(royaltyRecipient, royaltyPercentageBps)
    {
        _collectionMetadata = collectionMetadata;
        _pricePerMint = pricePerMint;
    }

    // =======================
    // SONG REGISTRATION
    // =======================

    /**
     * @notice Registers a song's metadata in the global registry.
     */
    function registerSong(
        uint256 songId,
        string calldata title,
        string calldata coverURI,
        string calldata audioURI,
        string calldata videoURI
    ) external onlyOwner {
        _songs[songId] = Song({
            title: title,
            coverURI: coverURI,
            audioURI: audioURI,
            videoURI: videoURI,
            exists: true
        });
        emit SongRegistered(songId, title);
    }

    // =======================
    // MINTING & ALBUM MGMT
    // =======================

    /**
     * @notice Mints an album NFT and automatically attaches the standard set of songs.
     * @param to The recipient of the album NFT.
     */
    function mintAlbum(address to) external payable {
        if (msg.sender != owner()) {
            require(msg.value >= _pricePerMint, "Insufficient payment");
        }

        uint256 tokenId = ++_nextAlbumTokenId;
        _safeMint(to, tokenId);

        // For this specific use case, we automatically add the 7 songs to the album
        for (uint256 songId = 1; songId <= TOTAL_SONGS_PER_ALBUM; songId++) {
            require(_songs[songId].exists, "Song not registered yet");
            _albumSongs[tokenId].push(songId);
            emit SongAddedToAlbum(tokenId, songId);
        }
    }

    /**
     * @notice Returns the list of songs associated with a specific album NFT.
     */
    function getAlbumSongs(
        uint256 tokenId
    ) external view returns (uint256[] memory) {
        require(ownerOf(tokenId) != address(0), "Token does not exist");
        return _albumSongs[tokenId];
    }

    /**
     * @notice Returns the metadata of a specific song.
     */
    function getSongMetadata(
        uint256 songId
    ) external view returns (Song memory) {
        require(_songs[songId].exists, "Song does not exist");
        return _songs[songId];
    }

    // =======================
    // ADMIN FUNCTIONS
    // =======================

    function setPrice(uint256 newPrice) external onlyOwner {
        _pricePerMint = newPrice;
    }

    function withdraw() external onlyOwner {
        (bool success, ) = owner().call{value: address(this).balance}("");
        require(success, "Transfer failed");
    }

    // =======================
    // OVERRIDES
    // =======================

    function supportsInterface(
        bytes4 interfaceId
    ) public view virtual override(ERC721AC, ERC2981) returns (bool) {
        return
            ERC721AC.supportsInterface(interfaceId) ||
            ERC2981.supportsInterface(interfaceId);
    }
}
