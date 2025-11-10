// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract SongNFT is ERC721URIStorage, Ownable {
    // Tracks the current token ID
    uint256 private _currentTokenId;
    // Price of the NFT
    uint256 public nftPrice;
    // Address of the artist
    address public artist;
    // URI of the audio file
    string public audioUri;
    // Accumulated royalties
    uint256 public royaltyBalance;
    // URI of the cover image
    string public coverUri;

    // Defining the struct NFTInfo to store comprehensive information of the NFT
    struct NftInfo {
        // Current token ID
        uint256 currentTokenId;
        // Price of the NFT
        uint256 nftPrice;
        // Address of the artist
        address artist;
        // URI of the audio file
        string audioUri;
        // Accumulated royalties
        uint256 royaltyBalance;
        // URI of the cover image
        string coverUri;
    }

    // Declaring a constant representing the royalty percentage (30%) on NFT minting
    uint256 public constant ROYALTY_PERCENTAGE = 30;

    constructor(string memory _name, string memory _symbol, uint256 _nftPrice, address _artist, string memory _audioUri, string memory _coverUri) ERC721(_name, _symbol) Ownable(msg.sender) {
        _currentTokenId = 0;
        nftPrice = _nftPrice;
        artist = _artist;
        audioUri = _audioUri;
        coverUri = _coverUri;
    }
}
