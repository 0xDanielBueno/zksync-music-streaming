######################################################################
########################## Init project ##############################
######################################################################

forge init zksync-music-streaming

forge install OpenZeppelin/openzeppelin-contracts

forge remappings

############################################################################
########################## Deploy and verify ###############################
############################################################################

# Deploy the contract
forge create src/Counter.sol:Counter \
  --rpc-url $zkEVM_RPC_URL \
  --account sepolia-zksync-keystore \
  --chain 300 \
  --verifier zksync \
  --verifier-url https://explorer.sepolia.era.zksync.dev/contract_verification \
  --verify \
  --zksync \
  --broadcast

# Verify the contract
forge verify-contract \
    --rpc-url $zkEVM_RPC_URL \
    --chain 300 \
    --verifier zksync \
    --verifier-url https://explorer.sepolia.era.zksync.dev/contract_verification \
    --zksync $CONTRACT_ADDRESS

######################################################################
########################## get the abi ###############################
######################################################################

# Hardhat
jq '.abi' artifacts/contracts/SongNFT.sol/SongNFT.json > abi.json

# Foundry
jq '.abi' out/SongNFT.sol/SongNFT.json > abi.json