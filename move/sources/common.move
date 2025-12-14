module tic_tac_toe::common {
    // === Imports ===
    use sui::object::UID;
    use std::vector;
    
    // === Constants ===
    
    // Board markers
    const MARK__: u8 = 0; // Empty cell
    const MARK_X: u8 = 1; // Player X marker
    const MARK_O: u8 = 2; // Player O marker
    
    // Trophy types
    const TROPHY_NONE: u8 = 0; // Game in progress
    const TROPHY_WIN: u8 = 1;  // Player won
    const TROPHY_DRAW: u8 = 2; // Game ended in draw
    
    // === Error Constants ===
    const EInvalidLocation: u64 = 0;     // Invalid board position
    const EWrongPlayer: u64 = 1;         // Wrong player attempting move
    const EAlreadyFilled: u64 = 2;       // Cell already occupied
    const EAlreadyFinished: u64 = 3;     // Game already completed
    const EInvalidEndState: u64 = 4;     // Invalid game end state
    
    // === Structs ===
    
    /// Trophy awarded to game participants
    public struct Trophy has key {
        id: UID,
        winner: address,
        kind: u8, // TROPHY_WIN or TROPHY_DRAW
    }
    
    // === Helper Functions ===
    
    /// Get empty marker constant
    public fun mark_empty(): u8 { MARK__ }
    
    /// Get X marker constant
    public fun mark_x(): u8 { MARK_X }
    
    /// Get O marker constant  
    public fun mark_o(): u8 { MARK_O }
    
    /// Get trophy none constant
    public fun trophy_none(): u8 { TROPHY_NONE }
    
    /// Get trophy win constant
    public fun trophy_win(): u8 { TROPHY_WIN }
    
    /// Get trophy draw constant
    public fun trophy_draw(): u8 { TROPHY_DRAW }
    
    // === Error Constants Access ===
    
    public fun e_invalid_location(): u64 { EInvalidLocation }
    public fun e_wrong_player(): u64 { EWrongPlayer }
    public fun e_already_filled(): u64 { EAlreadyFilled }
    public fun e_already_finished(): u64 { EAlreadyFinished }
    public fun e_invalid_end_state(): u64 { EInvalidEndState }
    
    // === Game Logic Utilities ===
    
    /// Check if a position is valid (0-2 for both row and col)
    public fun is_valid_position(row: u8, col: u8): bool {
        row < 3 && col < 3
    }
    
    /// Convert 2D position to 1D array index
    public fun position_to_index(row: u8, col: u8): u64 {
        (row as u64) * 3 + (col as u64)
    }
    
    /// Get marker at position in board
    public fun get_marker(board: &vector<u8>, row: u8, col: u8): u8 {
        let index = position_to_index(row, col);
        *vector::borrow(board, index)
    }
    
    /// Set marker at position in board
    public fun set_marker(board: &mut vector<u8>, row: u8, col: u8, marker: u8) {
        let index = position_to_index(row, col);
        *vector::borrow_mut(board, index) = marker;
    }
    
    /// Check if board position is empty
    public fun is_empty(board: &vector<u8>, row: u8, col: u8): bool {
        get_marker(board, row, col) == MARK__
    }
    
    /// Initialize empty board
    public fun new_board(): vector<u8> {
        vector[MARK__, MARK__, MARK__, MARK__, MARK__, MARK__, MARK__, MARK__, MARK__]
    }
    
    /// Check for winning condition
    /// Returns TROPHY_WIN if there's a winner, TROPHY_DRAW if board is full, TROPHY_NONE otherwise
    public fun check_game_status(board: &vector<u8>): u8 {
        // Check rows
        let mut i = 0;
        while (i < 3) {
            if (check_line(board, i, 0, 0, 1)) return TROPHY_WIN;
            i = i + 1;
        };
        
        // Check columns  
        let mut i = 0;
        while (i < 3) {
            if (check_line(board, 0, i, 1, 0)) return TROPHY_WIN;
            i = i + 1;
        };
        
        // Check diagonals
        if (check_line(board, 0, 0, 1, 1)) return TROPHY_WIN;
        if (check_diagonal_reverse(board)) return TROPHY_WIN;
        
        // Check for draw (board full)
        if (is_board_full(board)) return TROPHY_DRAW;
        
        TROPHY_NONE
    }
    
    /// Check if three markers in a line are the same and not empty
    fun check_line(board: &vector<u8>, start_row: u8, start_col: u8, row_delta: u8, col_delta: u8): bool {
        let first = get_marker(board, start_row, start_col);
        if (first == MARK__) return false;
        
        let second = get_marker(board, 
            ((start_row as u64) + (row_delta as u64)) as u8, 
            ((start_col as u64) + (col_delta as u64)) as u8
        );
        let third = get_marker(board, 
            ((start_row as u64) + 2 * (row_delta as u64)) as u8, 
            ((start_col as u64) + 2 * (col_delta as u64)) as u8
        );
        
        first == second && second == third
    }
    
    /// Check reverse diagonal (top-right to bottom-left)
    fun check_diagonal_reverse(board: &vector<u8>): bool {
        let first = get_marker(board, 0, 2);
        if (first == MARK__) return false;
        
        let second = get_marker(board, 1, 1);
        let third = get_marker(board, 2, 0);
        
        first == second && second == third
    }
    
    /// Check if the board is completely full
    fun is_board_full(board: &vector<u8>): bool {
        let mut i = 0;
        while (i < 9) {
            if (*vector::borrow(board, i) == MARK__) return false;
            i = i + 1;
        };
        true
    }
    
    /// Get player marker based on turn number (even = X, odd = O)
    public fun get_current_marker(turn: u8): u8 {
        if (turn % 2 == 0) MARK_X else MARK_O
    }
    
    /// Get next player marker
    public fun get_next_marker(turn: u8): u8 {
        if (turn % 2 == 0) MARK_O else MARK_X
    }
    
    /// Create a trophy NFT
    public fun mint_trophy(winner: address, kind: u8, ctx: &mut sui::tx_context::TxContext): Trophy {
        Trophy {
            id: sui::object::new(ctx),
            winner,
            kind,
        }
    }
    
    /// Transfer trophy to recipient
    public fun transfer_trophy(trophy: Trophy, recipient: address) {
        sui::transfer::transfer(trophy, recipient);
    }
    
    /// Get trophy winner
    public fun trophy_winner(trophy: &Trophy): address {
        trophy.winner
    }
    
    /// Get trophy kind  
    public fun trophy_kind(trophy: &Trophy): u8 {
        trophy.kind
    }
}