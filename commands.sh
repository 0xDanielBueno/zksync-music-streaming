forge init zksync-music-streaming

forge install OpenZeppelin/openzeppelin-contracts

forge remappings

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


git remote add origin https://github.com/0xDanielBueno/zksync-music-streaming.git
git branch -M boilerplate01
git push -u origin boilerplate01