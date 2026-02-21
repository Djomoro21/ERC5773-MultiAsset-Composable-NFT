// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

import {Test} from "forge-std/Test.sol";
import {AlbumMoffou5773} from "../src/Album5773.sol";

contract Album5773Test is Test {
    AlbumMoffou5773 public album;
    address public owner = address(0x1);
    address public user = address(0x2);
    address public royaltyRecipient = address(0x3);

    function setUp() public {
        vm.startPrank(owner);
        album = new AlbumMoffou5773(
            "ipfs://collection-metadata",
            100, // maxSupply
            royaltyRecipient,
            1000, // 10%
            0.01 ether // pricePerMint
        );
        vm.stopPrank();
    }

    function test_Deployment() public {
        assertEq(album.name(), "Salif Keita - Moffou");
        assertEq(album.symbol(), "MOFFOU");
        assertEq(album.owner(), owner);
    }

    function test_MintByOwner() public {
        vm.prank(owner);
        album.mintAlbum(user);
        assertEq(album.balanceOf(user), 1);
        assertEq(album.totalSupply(), 1);
    }

    function test_RegisterSongAssets() public {
        vm.startPrank(owner);
        album.registerSongAssets(
            1,
            "ipfs://cover",
            "ipfs://audio",
            "ipfs://video"
        );

        (uint64 cover, , , bool exists) = album.songs(1);
        assertTrue(exists);
        assertNotEq(cover, 0);
        vm.stopPrank();
    }

    function test_Revert_MintWithoutPayment() public {
        vm.prank(user);
        // Standard RMRK mint function from RMRKMultiAssetLazyMintNative
        vm.expectRevert(); // Should revert because price is 0.01 ether
        album.mint{value: 0}(user, 1);
    }
}
