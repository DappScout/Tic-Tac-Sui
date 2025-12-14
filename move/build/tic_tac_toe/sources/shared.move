module tic_tac_toe::shared {
    // === Imports ===
    use sui::object::{Self, UID, ID};
    use sui::transfer;
    use sui::tx_context::{Self, TxContext};
    use sui::event;
    use std::option;
    use tic_tac_toe::common::{Self, Trophy};
    
    // === Structs ===
    
    /// Shared game object that both players can modify directly
    public struct Game has key {
        id: UID,
        board: vector<u8>,
        turn: u8,
        x: address, // Player X address
        o: address, // Player O address
    }
    
    // === Events ===
    
    /// Emitted when a player makes a move
    public struct MoveMade has copy, drop {
        game: ID,
        player: address,
        row: u8,
        col: u8,
        marker: u8,
        turn: u8,
    }
    
    /// Emitted when game ends
    public struct GameEnd has copy, drop {
        game: ID,
        winner: option::Option<address>,
        status: u8, // TROPHY_WIN or TROPHY_DRAW
    }
    
    // === Public Functions ===
    
    /// Create a new shared game between two players
    public fun new(x: address, o: address, ctx: &mut TxContext) {
        let game = Game {
            id: object::new(ctx),
            board: common::new_board(),
            turn: 0,
            x,
            o,
        };
        
        // Make it a shared object
        transfer::share_object(game);
    }
    
    /// Player places their mark directly on the shared board
    public fun place_mark(game: &mut Game, row: u8, col: u8, ctx: &mut TxContext) {
        // Game must not be finished
        assert!(common::check_game_status(&game.board) == common::trophy_none(), common::e_already_finished());
        
        // Validate position
        assert!(common::is_valid_position(row, col), common::e_invalid_location());
        
        // Validate correct player and get their marker
        let sender = tx_context::sender(ctx);
        let (current_player, next_player, current_marker) = next_player_info(game);
        assert!(current_player == sender, common::e_wrong_player());
        
        // Validate position is empty
        assert!(common::is_empty(&game.board, row, col), common::e_already_filled());
        
        // Place the marker
        common::set_marker(&mut game.board, row, col, current_marker);
        game.turn = game.turn + 1;
        
        // Emit move event
        event::emit(MoveMade {
            game: object::id(game),
            player: sender,
            row,
            col,
            marker: current_marker,
            turn: game.turn - 1, // Turn before increment
        });
        
        // Check game status
        let game_status = common::check_game_status(&game.board);
        
        if (game_status == common::trophy_win()) {
            // Current player won
            let trophy = common::mint_trophy(current_player, common::trophy_win(), ctx);
            common::transfer_trophy(trophy, current_player);
            
            event::emit(GameEnd { 
                game: object::id(game),
                winner: option::some(current_player),
                status: common::trophy_win()
            });
        } else if (game_status == common::trophy_draw()) {
            // Game ended in draw - both players get trophies
            let trophy1 = common::mint_trophy(current_player, common::trophy_draw(), ctx);
            let trophy2 = common::mint_trophy(next_player, common::trophy_draw(), ctx);
            common::transfer_trophy(trophy1, current_player);
            common::transfer_trophy(trophy2, next_player);
            
            event::emit(GameEnd { 
                game: object::id(game),
                winner: option::none(),
                status: common::trophy_draw()
            });
        }
        // If game continues, no additional action needed - next player can move
    }
    
    /// Delete/burn a completed shared game  
    public fun burn_game(game: Game) {
        // Only allow burning if game is finished
        assert!(common::check_game_status(&game.board) != common::trophy_none(), common::e_already_finished());
        
        let Game { id, board: _, turn: _, x: _, o: _ } = game;
        object::delete(id);
    }
    
    // === View Functions ===
    
    /// Get current game board state
    public fun board(game: &Game): &vector<u8> {
        &game.board
    }
    
    /// Get current turn number
    public fun turn(game: &Game): u8 {
        game.turn
    }
    
    /// Get player X address
    public fun player_x(game: &Game): address {
        game.x
    }
    
    /// Get player O address
    public fun player_o(game: &Game): address {
        game.o
    }
    
    /// Check if game has ended
    public fun has_ended(game: &Game): bool {
        common::check_game_status(&game.board) != common::trophy_none()
    }
    
    /// Get current game status
    public fun game_status(game: &Game): u8 {
        common::check_game_status(&game.board)
    }
    
    /// Get whose turn it is currently
    public fun whose_turn(game: &Game): address {
        let (current_player, _next_player, _marker) = next_player_info(game);
        current_player
    }
    
    /// Check if it's a specific player's turn
    public fun is_players_turn(game: &Game, player: address): bool {
        whose_turn(game) == player
    }
    
    /// Get the marker for current turn
    public fun current_marker(game: &Game): u8 {
        common::get_current_marker(game.turn)
    }
    
    /// Get marker at specific position
    public fun marker_at(game: &Game, row: u8, col: u8): u8 {
        common::get_marker(&game.board, row, col)
    }
    
    /// Check if position is empty
    public fun is_position_empty(game: &Game, row: u8, col: u8): bool {
        common::is_empty(&game.board, row, col)
    }
    
    // === Helper Functions ===
    
    /// Get information about current and next players
    fun next_player_info(game: &Game): (address, address, u8) {
        let current_marker = common::get_current_marker(game.turn);
        if (current_marker == common::mark_x()) {
            (game.x, game.o, common::mark_x())
        } else {
            (game.o, game.x, common::mark_o())
        }
    }
    
}