-include .env

.PHONY: all test clean build deploy-anvil deploy-arb-sepolia deploy-arbitrum

help:
	@echo "Usage:"
	@echo "  make build             - Build the contracts"
	@echo "  make test              - Run tests"
	@echo "  make deploy-anvil      - Deploy to local Anvil node"
	@echo "  make deploy-arb-sepolia - Deploy and verify on Arbitrum Sepolia"
	@echo "  make deploy-arbitrum   - Deploy and verify on Arbitrum One mainnet"

build:; forge build

test:; forge test

clean:; forge clean

# Deployment Targets (Deploy & Verify combined)

deploy-anvil:
	@forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast -vvvv

deploy-arb-sepolia:
	@forge script script/Deploy.s.sol --rpc-url $(ARB_SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --verify --etherscan-api-key $(ARBISCAN_API_KEY) --slow --gas-estimate-multiplier 200 -vvvv

deploy-arbitrum:
	@forge script script/Deploy.s.sol --rpc-url $(ARBITRUM_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --verify --verifier etherscan --verifier-url https://api.arbiscan.io/api --etherscan-api-key $(ARBISCAN_API_KEY) --slow --legacy -vvvv

# Verification Fallback
verify-arb-sepolia:
	@forge script script/Deploy.s.sol --rpc-url $(ARB_SEPOLIA_RPC_URL) --verify --etherscan-api-key $(ARBISCAN_API_KEY) --resume --slow -vvvv

verify-arbitrum:
	@forge script script/Deploy.s.sol --rpc-url $(ARBITRUM_RPC_URL) --verify --verifier etherscan --verifier-url https://api.arbiscan.io/api --etherscan-api-key $(ARBISCAN_API_KEY) --resume --slow -vvvv

# Utility
check-balance:
	@cast balance --rpc-url $(ARB_SEPOLIA_RPC_URL) $(shell cast wallet address --private-key $(PRIVATE_KEY))
