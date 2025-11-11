// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

/**
 * @title Import Base ERC721 Implementation
 * @dev This is the core OpenZeppelin implementation of the EIP-721 standard,
 * which provides the essential functionalities for a non-fungible token (NFT).
 * It includes mechanisms for tracking ownership, transferring tokens, and managing approvals.
 * Our contract will inherit from this to become a standard ERC721 token.
 */
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

/**
 * @title Import ERC721URIStorage Extension
 * @dev This OpenZeppelin extension of the ERC721 standard is used to manage
 * metadata URIs individually for each token. Unlike the base ERC721,
 * which usually concatenates a base URI with the token ID, this extension stores
 * the full URI for each token, allowing for greater flexibility (e.g., using IPFS URIs).
 */
import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";

/**
 * @title Import Ownable Access Control
 * @dev This contract provides a basic access control mechanism where there is an
 * account (an owner) that is granted exclusive access to specific functions.
 * It is used to secure administrative functions, such as minting new tokens or
 * changing contract settings, by restricting their use to the contract owner via the
 * `onlyOwner` modifier.
 */
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title SongNFT
 * @author [Seu Nome ou Nome do Projeto]
 * @notice This contract creates and manages unique non-fungible tokens (NFTs)
 * that represent ownership of a digital song.
 * @dev Implements the ERC721 standard with individual metadata URIs via ERC721URIStorage
 * and includes an ownership model for administrative control via Ownable.
 */
contract SongNFT is ERC721URIStorage, Ownable {
    /**
     * @dev A counter to automatically generate unique, sequential token IDs for each new NFT minted.
     * It is declared private to prevent external contracts from accessing or modifying it directly.
     * It starts at 0 and increments after each mint.
     */
    uint256 private _currentTokenId;

    /**
     * @notice The fixed price in wei required to mint one SongNFT.
     * @dev This public variable stores the minting cost. Users must send this amount of Ether
     * with their mint transaction.
     */
    uint256 public nftPrice;

    /**
     * @notice The wallet address of the song's artist.
     * @dev This address is designated to receive royalty payments collected by the contract.
     */
    address public artist;

    /**
     * @notice The URI pointing to the master audio file of the song (e.g., an IPFS hash).
     * @dev This is a contract-level URI, meaning all NFTs minted from this contract initially
     * represent the same underlying song audio.
     */
    string public audioUri;

    /**
     * @notice The total amount of royalties collected from mints that are currently held by this contract.
     * @dev This balance accumulates as NFTs are minted and can be withdrawn by the designated artist.
     * It acts as an internal accounting variable before withdrawal.
     */
    uint256 public royaltyBalance;

    /**
     * @notice The URI pointing to the cover art image for the song.
     * @dev Used by front-ends and marketplaces like OpenSea to display a visual for the NFT collection.
     */
    string public coverUri;

    /**
     * @title NftInfo Struct
     * @notice A data structure designed to aggregate and return all key public information
     * about the SongNFT contract's state in a single query.
     * @dev This struct is typically used as a return type for a view function to provide
     * a comprehensive overview for front-end applications, reducing the number of on-chain calls.
     */
    struct NftInfo {
        /**
         * @notice The ID of the most recently minted token. Represents the total supply.
         */
        uint256 currentTokenId;
        /**
         * @notice The current price in wei to mint a new NFT.
         */
        uint256 nftPrice;
        /**
         * @notice The wallet address of the artist designated to receive royalties.
         */
        address artist;
        /**
         * @notice The URI pointing to the master audio file associated with this collection (e.g., on IPFS).
         */
        string audioUri;
        /**
         * @notice The current balance of royalties (in wei) held by the contract pending withdrawal.
         */
        uint256 royaltyBalance;
        /**
         * @notice The URI pointing to the cover art for the collection, used by UIs and marketplaces.
         */
        string coverUri;
    }

    /**
     * @notice The percentage of the NFT mint price designated as a royalty for the artist.
     * @dev A constant variable defining the royalty fee, set to 30 to represent 30%.
     * To calculate the royalty amount, the mint price should be multiplied by this value
     * and then divided by 100. Using a `constant` is gas-efficient as the value is
     * embedded directly into the contract's bytecode and cannot be changed after deployment.
     * For example: `royaltyAmount = (nftPrice * ROYALTY_PERCENTAGE) / 100;`
     */
    uint256 public constant ROYALTY_PERCENTAGE = 30;

    /**
     * @notice Initializes the contract and sets its initial state.
     * @dev This constructor runs only once when the contract is deployed. It sets the
     * token's name and symbol, establishes the deployer as the owner (`Ownable`),
     * and configures the core parameters for the NFT collection like price and artist address.
     * @param _name The public name for this NFT collection (e.g., "My Song").
     * @param _symbol The ticker symbol for this collection (e.g., "MYSNG").
     * @param _nftPrice The initial price in wei required to mint one NFT.
     * @param _artist The wallet address of the artist who will receive royalties.
     * @param _audioUri The URI pointing to the master audio file for the collection.
     * @param _coverUri The URI pointing to the cover art for the collection.
     */
    constructor(
        string memory _name,
        string memory _symbol,
        uint256 _nftPrice,
        address _artist,
        string memory _audioUri,
        string memory _coverUri
    ) ERC721(_name, _symbol) Ownable(msg.sender) {
        _currentTokenId = 0;
        nftPrice = _nftPrice;
        artist = _artist;
        audioUri = _audioUri;
        coverUri = _coverUri;
    }

    /**
     * @notice Emitted when a new NFT is successfully minted.
     * @dev Logs the token ID, the buyer's address, and the price paid.
     * This event allows off-chain services to track new token creation and ownership.
     * @param tokenId The unique ID of the newly minted token.
     * @param buyer The address of the account that received the NFT.
     * @param price The price in wei paid for the mint.
     */
    event NFTMinted(uint256 indexed tokenId, address indexed buyer, uint256 price);

    /**
     * @notice Emitted when a royalty is generated from a new mint.
     * @dev Logs the royalty amount collected from a specific mint, providing a transparent
     * on-chain record of revenue generation before it is paid out.
     * @param tokenId The ID of the token whose mint generated this royalty.
     * @param amount The royalty amount in wei that was added to the contract's balance.
     */
    event RoyaltyCollected(uint256 indexed tokenId, uint256 amount);

    /**
     * @notice Emitted when the artist withdraws their accumulated royalties.
     * @dev Signals that the artist has claimed their earnings. This is crucial for
     * financial auditing and tracking the flow of funds out of the contract.
     * @param artist The address of the artist who received the royalty payment.
     * @param amount The total amount of royalties in wei paid out in the transaction.
     */
    event RoyaltyPaid(address indexed artist, uint256 amount);
}
