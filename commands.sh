############################################################################
############################# Init project #################################
############################################################################

cast wallet import sepolia-zksync-keystore --interactive

forge init zksync-music-streaming

forge install OpenZeppelin/openzeppelin-contracts

forge remappings

############################################################################
########################## Deploy and verify ###############################
############################################################################

# Deploy the contract
forge create src/SongNFT.sol:SongNFT \
  --zksync \
  --verifier zksync \
  --rpc-url $zkEVM_RPC_URL \
  --account sepolia-zksync-keystore \
  --chain 300 \
  --verifier-url https://explorer.sepolia.era.zksync.dev/contract_verification \
  --slow \
  --broadcast

# Verify the contract
forge verify-contract \
    --rpc-url $zkEVM_RPC_URL \
    --chain 300 \
    --verifier zksync \
    --verifier-url https://explorer.sepolia.era.zksync.dev/contract_verification \
    --zksync $CONTRACT_ADDRESS

############################################################################
############################# get the abi ##################################
############################################################################

# Hardhat
jq '.abi' artifacts/contracts/SongNFT.sol/SongNFT.json > abi.json

# Foundry
jq '.abi' out/SongNFT.sol/SongNFT.json > abi.json