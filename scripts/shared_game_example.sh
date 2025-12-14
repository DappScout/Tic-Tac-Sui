#!/bin/bash

# Shared Game Example Script
# Demonstrates a complete tic-tac-toe game using the shared object version

set -e

# Load environment variables
if [ -f ".env" ]; then
    source .env
else
    echo "❌ Error: .env file not found. Please deploy the package first using deploy.sh"
    exit 1
fi

if [ -z "$PACKAGE_ID" ]; then
    echo "❌ Error: PACKAGE_ID not set. Please deploy the package first."
    exit 1
fi

echo "🎮 Shared Tic-Tac-Toe Game Example"
echo "📦 Using Package ID: $PACKAGE_ID"
echo ""

# Get current address as default player
CURRENT_ADDRESS=$(sui client active-address)
echo "👤 Current address: $CURRENT_ADDRESS"

# For demo purposes, we'll use the same address for both players
# In a real game, you'd have two different addresses
PLAYER_X=$CURRENT_ADDRESS
PLAYER_O=$CURRENT_ADDRESS

echo "🆚 Player X: $PLAYER_X"
echo "🆚 Player O: $PLAYER_O"
echo ""

# Step 1: Create a new shared game
echo "📝 Step 1: Creating a new shared game..."
CREATE_OUTPUT=$(sui client call \
  --package $PACKAGE_ID \
  --module shared \
  --function new \
  --args $PLAYER_X $PLAYER_O \
  --gas-budget 10000000 \
  --json)

# Extract game object ID
GAME_ID=$(echo "$CREATE_OUTPUT" | jq -r '.objectChanges[] | select(.objectType | contains("::shared::Game")) | .objectId')

if [ "$GAME_ID" = "null" ] || [ -z "$GAME_ID" ]; then
    echo "❌ Failed to create game"
    echo "Raw output: $CREATE_OUTPUT"
    exit 1
fi

echo "✅ Game created successfully!"
echo "🎯 Game ID: $GAME_ID"
echo ""

# Step 2: Make some moves
echo "📝 Step 2: Playing the game..."

echo "🎯 Player X move: (0,0)"
sui client call \
  --package $PACKAGE_ID \
  --module shared \
  --function place_mark \
  --args $GAME_ID 0 0 \
  --gas-budget 10000000 > /dev/null

echo "🎯 Player O move: (1,1)"
sui client call \
  --package $PACKAGE_ID \
  --module shared \
  --function place_mark \
  --args $GAME_ID 1 1 \
  --gas-budget 10000000 > /dev/null

echo "🎯 Player X move: (0,1)"
sui client call \
  --package $PACKAGE_ID \
  --module shared \
  --function place_mark \
  --args $GAME_ID 0 1 \
  --gas-budget 10000000 > /dev/null

echo "🎯 Player O move: (2,2)"
sui client call \
  --package $PACKAGE_ID \
  --module shared \
  --function place_mark \
  --args $GAME_ID 2 2 \
  --gas-budget 10000000 > /dev/null

echo "🎯 Player X move: (0,2) - Winning move!"
FINAL_MOVE=$(sui client call \
  --package $PACKAGE_ID \
  --module shared \
  --function place_mark \
  --args $GAME_ID 0 2 \
  --gas-budget 10000000 \
  --json)

echo ""
echo "✅ Game completed!"

# Check for trophies
TROPHY_ID=$(echo "$FINAL_MOVE" | jq -r '.objectChanges[] | select(.objectType | contains("::common::Trophy")) | .objectId')

if [ "$TROPHY_ID" != "null" ] && [ -n "$TROPHY_ID" ]; then
    echo "🏆 Trophy awarded: $TROPHY_ID"
fi

# Step 3: View final game state
echo ""
echo "📊 Final game state:"
sui client object $GAME_ID --json | jq '.content.fields'

echo ""
echo "🎉 Example completed successfully!"
echo "💡 Game ID for reference: $GAME_ID"