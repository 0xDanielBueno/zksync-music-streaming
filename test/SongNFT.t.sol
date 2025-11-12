// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {SongNft} from "../src/SongNFT.sol";

contract SongNFTTest is Test {
    SongNft public songNft;

    address public ower = makeAddr("owner");
    address public artist = makeAddr("artist");

    string constant NAME = "Test Song NFT";
    string constant SYMBOL = "TSNFT";
    uint256 constant NFT_PRICE = 0.1 ether;
    string constant AUDIO_URI = "https://example.com/audio.mp3";
    string constant COVER_URI = "https://example.com/cover.jpg";

    function setUp() public {
        vm.prank(ower);
        songNft = new SongNft(NAME, SYMBOL, NFT_PRICE, artist, AUDIO_URI, COVER_URI);
    }

    function test_if_properties_of_SongNFT_are_set_correctly() public view {
        assertEq(songNft.name(), NAME, "Name should match");
        assertEq(songNft.symbol(), SYMBOL, "Symbol should match");
        assertEq(songNft.nftPrice(), NFT_PRICE, "NFT price should match");
        assertEq(songNft.artist(), artist, "Artist address should match");
        assertEq(songNft.audioUri(), AUDIO_URI, "Audio URI should match");
        assertEq(songNft.coverUri(), COVER_URI, "Cover URI should match");
        assertEq(songNft.royaltyBalance(), 0, "Initial royalty balance should be 0");
    }

    function test_if_owner_is_set_correctly() public view {
        assertEq(songNft.owner(), ower, "Owner should match");
    }

    function test_if_royalty_percent_is_set_correctly() public view {
        assertEq(songNft.ROYALTY_PERCENTAGE(), 30, "Royalty percent should match");
    }

    function test_if_this_contract_is_ERC721() public view {
        assertTrue(songNft.supportsInterface(0x80ac58cd), "ERC721 interface should be supported");
        assertTrue(songNft.supportsInterface(0x49064906), "ERC721URIStorage interface should be supported");
    }
}
