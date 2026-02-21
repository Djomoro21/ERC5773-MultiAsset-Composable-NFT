// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {AlbumMoffou5773} from "../src/Album5773.sol";
import {AlbumNFT} from "../src/AlbumNFT.sol";

contract DeployAlbum is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envOr(
            "PRIVATE_KEY",
            uint256(
                0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
            )
        );
        address royaltyRecipient = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        // 1. Deploy RMRK Variant (Album5773)
        // Note: RMRK version uses InitData struct in recent versions
        AlbumMoffou5773 album5773 = new AlbumMoffou5773(
            "ipfs://collection-metadata-cid",
            1000,
            royaltyRecipient,
            1000, // 10%
            0.01 ether
        );
        console2.log("Album5773 (RMRK) deployed at:", address(album5773));

        // 2. Deploy Custom/LB Variant (AlbumNFT)
        AlbumNFT albumNFT = new AlbumNFT(
            "ipfs://collection-metadata-cid",
            0.01 ether,
            royaltyRecipient,
            1000 // 10%
        );
        console2.log("AlbumNFT (LimitBreak) deployed at:", address(albumNFT));

        // 3. Post-deployment Setup: Register Song 1 example
        albumNFT.registerSong(
            1,
            "Moffou Track 1",
            "ipfs://cover-cid",
            "ipfs://audio-cid",
            "ipfs://video-cid"
        );
        console2.log("Registered Song 1 in AlbumNFT");

        vm.stopBroadcast();
    }
}
