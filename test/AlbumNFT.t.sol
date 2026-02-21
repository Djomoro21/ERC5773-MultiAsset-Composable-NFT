// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

import {Test} from "forge-std/Test.sol";
import {AlbumNFT} from "../src/AlbumNFT.sol";

contract AlbumNFTTest is Test {
    AlbumNFT public album;
    address public owner = address(0x1);
    address public user = address(0x2);
    address public royaltyRecipient = address(0x3);

    function setUp() public {
        vm.startPrank(owner);
        album = new AlbumNFT(
            "ipfs://collection-metadata",
            0.01 ether,
            royaltyRecipient,
            1000 // 10%
        );

        // Register necessary songs
        for (uint256 i = 1; i <= 7; i++) {
            album.registerSong(
                i,
                "Song Title",
                "ipfs://cover",
                "ipfs://audio",
                "ipfs://video"
            );
        }
        vm.stopPrank();
    }

    function test_AlbumNFT_Mint() public {
        vm.deal(user, 1 ether);
        vm.prank(user);
        album.mintAlbum{value: 0.01 ether}(user);

        assertEq(album.balanceOf(user), 1);
        uint256[] memory songIds = album.getAlbumSongs(1);
        assertEq(songIds.length, 7);
    }

    function test_AlbumNFT_RoyaltyInfo() public {
        (address recipient, uint256 amount) = album.royaltyInfo(1, 100 ether);
        assertEq(recipient, royaltyRecipient);
        assertEq(amount, 10 ether);
    }

    function test_AlbumNFT_Revert_NonOwnerRegister() public {
        vm.prank(user);
        vm.expectRevert();
        album.registerSong(8, "Title", "URI", "URI", "URI");
    }

    function test_AlbumNFT_Withdraw() public {
        vm.deal(address(album), 1 ether);
        uint256 ownerInitial = owner.balance;

        vm.prank(owner);
        album.withdraw();

        assertEq(owner.balance, ownerInitial + 1 ether);
    }
}
