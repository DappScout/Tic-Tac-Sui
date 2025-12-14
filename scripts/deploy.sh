#!/bin/bash

# Tic-Tac-Toe Deployment Script
# This script deploys the tic-tac-toe package to Sui testnet

set -e

echo "🚀 Deploying Tic-Tac-Toe to Sui Testnet..."

# Check if sui is installed
if ! command -v sui &> /dev/null; then
    echo "❌ Error: Sui CLI is not installed. Please install it first."
    echo "Visit: https://docs.sui.io/build/install"
    exit 1
fi

# Check if we're in the right directory
if [ ! -f "move/Move.toml" ]; then
    echo "❌ Error: Please run this script from the tic-tac-toe project root directory"
    exit 1
fi

# Build the project first
echo "🔨 Building the project..."
cd move
sui move build

# Deploy to testnet
echo "📦 Publishing to testnet..."
DEPLOY_OUTPUT=$(sui client publish --gas-budget 50000000 --json)

# Extract package ID
PACKAGE_ID=$(echo "$DEPLOY_OUTPUT" | jq -r '.objectChanges[] | select(.type == "published") | .packageId')

if [ "$PACKAGE_ID" = "null" ] || [ -z "$PACKAGE_ID" ]; then
    echo "❌ Failed to extract package ID from deployment output"
    echo "Raw output: $DEPLOY_OUTPUT"
    exit 1
fi

echo "✅ Successfully deployed!"
echo "📋 Package ID: $PACKAGE_ID"

# Save package ID to file
cd ..
echo "$PACKAGE_ID" > package_id.txt
echo "💾 Package ID saved to package_id.txt"

# Create environment file
cat > .env << EOF
PACKAGE_ID=$PACKAGE_ID
NETWORK=testnet
EOF

echo "📄 Environment variables saved to .env"
echo ""
echo "🎮 Next steps:"
echo "1. Set the package ID: export PACKAGE_ID=$PACKAGE_ID"
echo "2. Use the scripts in the scripts/ directory to interact with the game"
echo "3. Check the README.md for detailed usage instructions"