module tic_tac_toe::owned {
    // === Imports ===
    use sui::object::{Self, UID, ID};
    use sui::transfer::{Self, Receiving};
    use sui::tx_context::{Self, TxContext};
    use sui::event;
    use std::option;
    use tic_tac_toe::common::{Self, Trophy};
    
    // === Structs ===
    
    /// Game object owned by admin, players interact via Mark objects
    public struct Game has key, store {
        id: UID,
        board: vector<u8>,
        turn: u8,
        x: address,        // Player X address
        o: address,        // Player O address  
        admin: vector<u8>, // Admin public key for multisig (empty for regular admin)
    }
    
    /// Capability to take the next turn
    public struct TurnCap has key {
        id: UID,
        game: ID, // ID of the associated game
    }
    
    /// Mark sent by player to indicate their intended move
    public struct Mark has key, store {
        id: UID,
        player: address,
        row: u8,
        col: u8,
    }
    
    // === Events ===
    
    /// Emitted when a player sends a mark
    public struct MarkSent has copy, drop {
        game: ID,
        mark: ID,
        player: address,
        row: u8,
        col: u8,
    }
    
    /// Emitted when game ends
    public struct GameEnd has copy, drop {
        game: ID,
        winner: option::Option<address>,
        status: u8, // TROPHY_WIN or TROPHY_DRAW
    }
    
    // === Public Functions ===
    
    /// Create a new game between two players
    /// Returns the Game object - caller must transfer to admin
    public fun new(x: address, o: address, admin: vector<u8>, ctx: &mut TxContext): Game {
        let game = Game {
            id: object::new(ctx),
            board: common::new_board(),
            turn: 0,
            x,
            o,
            admin,
        };
        
        // Give first turn to player X
        let turn_cap = TurnCap {
            id: object::new(ctx),
            game: object::id(&game),
        };
        
        transfer::transfer(turn_cap, x);
        game
    }
    
    /// Player sends their move by creating and transferring a Mark
    public fun send_mark(cap: TurnCap, row: u8, col: u8, ctx: &mut TxContext) {
        assert!(common::is_valid_position(row, col), common::e_invalid_location());
        
        let TurnCap { id, game } = cap;
        object::delete(id);
        
        let sender = tx_context::sender(ctx);
        let mark = Mark {
            id: object::new(ctx),
            player: sender,
            row,
            col,
        };
        
        // Emit event for admin service
        event::emit(MarkSent { 
            game, 
            mark: object::id(&mark),
            player: sender,
            row,
            col,
        });
        
        // Send mark to game object using dynamic object fields
        transfer::transfer(mark, object::id_to_address(&game));
    }
    
    /// Admin places the mark on the board (called by admin or multisig)
    public fun place_mark(game: &mut Game, mark: Receiving<Mark>, ctx: &mut TxContext) {
        // Game must not be finished
        assert!(common::check_game_status(&game.board) == common::trophy_none(), common::e_already_finished());
        
        // Receive and destructure the mark
        let Mark { id, row, col, player } = transfer::receive(&mut game.id, mark);
        object::delete(id);
        
        // Validate it's the correct player's turn
        let (current_player, next_player, current_marker) = next_player_info(game);
        assert!(current_player == player, common::e_wrong_player());
        
        // Validate position is empty
        assert!(common::is_empty(&game.board, row, col), common::e_already_filled());
        
        // Place the marker
        common::set_marker(&mut game.board, row, col, current_marker);
        game.turn = game.turn + 1;
        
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
        } else {
            // Game continues - give turn cap to next player
            let turn_cap = TurnCap { 
                id: object::new(ctx), 
                game: object::id(game) 
            };
            transfer::transfer(turn_cap, next_player);
        }
    }
    
    /// Delete/burn a completed game
    public fun burn_game(game: Game) {
        let Game { id, board: _, turn: _, x: _, o: _, admin: _ } = game;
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
    
    /// Get admin key
    public fun admin(game: &Game): &vector<u8> {
        &game.admin
    }
    
    /// Get game ID from TurnCap
    public fun turn_cap_game(cap: &TurnCap): ID {
        cap.game
    }
    
    /// Check if game has ended
    public fun has_ended(game: &Game): bool {
        common::check_game_status(&game.board) != common::trophy_none()
    }
    
    /// Get current game status
    public fun game_status(game: &Game): u8 {
        common::check_game_status(&game.board)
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