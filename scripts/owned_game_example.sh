#!/bin/bash

# Owned Game Example Script
# Demonstrates the centralized tic-tac-toe game implementation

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

echo "🎮 Owned Tic-Tac-Toe Game Example"
echo "📦 Using Package ID: $PACKAGE_ID"
echo ""

# Get current address (will act as admin and both players for demo)
CURRENT_ADDRESS=$(sui client active-address)
ADMIN_ADDRESS=$CURRENT_ADDRESS
PLAYER_X=$CURRENT_ADDRESS  
PLAYER_O=$CURRENT_ADDRESS

echo "👤 Admin: $ADMIN_ADDRESS"
echo "🆚 Player X: $PLAYER_X"
echo "🆚 Player O: $PLAYER_O"
echo ""

# Step 1: Create a new owned game
echo "📝 Step 1: Creating a new owned game..."
CREATE_OUTPUT=$(sui client call \
  --package $PACKAGE_ID \
  --module owned \
  --function new \
  --args $PLAYER_X $PLAYER_O "[]" \
  --gas-budget 10000000 \
  --json)

# Extract game object ID and TurnCap ID
GAME_ID=$(echo "$CREATE_OUTPUT" | jq -r '.objectChanges[] | select(.objectType | contains("::owned::Game")) | .objectId')
TURN_CAP_ID=$(echo "$CREATE_OUTPUT" | jq -r '.objectChanges[] | select(.objectType | contains("::owned::TurnCap")) | .objectId')

if [ "$GAME_ID" = "null" ] || [ -z "$GAME_ID" ]; then
    echo "❌ Failed to create game"
    exit 1
fi

echo "✅ Game created successfully!"
echo "🎯 Game ID: $GAME_ID"
echo "🎫 Turn Cap ID: $TURN_CAP_ID"
echo ""

# Step 2: Transfer game to admin
echo "📝 Step 2: Transferring game to admin..."
sui client transfer \
  --object-id $GAME_ID \
  --to $ADMIN_ADDRESS \
  --gas-budget 1000000 > /dev/null

echo "✅ Game transferred to admin"
echo ""

# Step 3: First move - Player X sends mark
echo "📝 Step 3: Player X sends first mark (0,0)..."
SEND_MARK_OUTPUT=$(sui client call \
  --package $PACKAGE_ID \
  --module owned \
  --function send_mark \
  --args $TURN_CAP_ID 0 0 \
  --gas-budget 10000000 \
  --json)

echo "✅ Mark sent successfully"

# The TurnCap is consumed, and a Mark object is created
# Extract the Mark object ID from events (it's sent to the game)
echo "📧 Mark sent to game for admin processing"
echo ""

echo "⚠️  Note: In the owned version, the admin needs to call place_mark"
echo "   to actually place the mark on the board. This requires receiving"
echo "   the Mark object that was sent to the game."
echo ""
echo "💡 This demonstrates the two-step process of the owned version:"
echo "   1. Player sends mark intention"
echo "   2. Admin processes and places the mark"
echo ""

# Step 4: View game state
echo "📊 Game state (should show empty board as mark not yet placed):"
sui client object $GAME_ID --json | jq '.content.fields.board'

echo ""
echo "🎉 Owned game example completed!"
echo "💡 Game ID for reference: $GAME_ID"
echo ""
echo "📚 To complete this game, the admin would need to:"
echo "   1. Call place_mark with the received Mark object"
echo "   2. Continue the alternating send_mark/place_mark cycle"