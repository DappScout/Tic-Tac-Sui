#[test_only]
module tic_tac_toe::simple_tests {
    use tic_tac_toe::common;
    
    #[test]
    fun test_common_utilities() {
        // Test constants
        assert!(common::mark_empty() == 0);
        assert!(common::mark_x() == 1);
        assert!(common::mark_o() == 2);
        
        // Test position validation
        assert!(common::is_valid_position(0, 0));
        assert!(common::is_valid_position(2, 2));
        assert!(!common::is_valid_position(3, 0));
        assert!(!common::is_valid_position(0, 3));
        
        // Test position to index conversion
        assert!(common::position_to_index(0, 0) == 0);
        assert!(common::position_to_index(1, 1) == 4);
        assert!(common::position_to_index(2, 2) == 8);
    }
    
    #[test]
    fun test_board_operations() {
        let board = common::new_board();
        assert!(vector::length(&board) == 9);
        assert!(common::is_empty(&board, 0, 0));
        assert!(common::get_marker(&board, 1, 1) == common::mark_empty());
        
        // Test win detection on empty board
        assert!(common::check_game_status(&board) == common::trophy_none());
    }
    
    #[test]
    fun test_win_conditions() {
        let mut board = common::new_board();
        
        // Test horizontal win (top row)
        common::set_marker(&mut board, 0, 0, common::mark_x());
        common::set_marker(&mut board, 0, 1, common::mark_x());
        common::set_marker(&mut board, 0, 2, common::mark_x());
        assert!(common::check_game_status(&board) == common::trophy_win());
        
        // Reset board for vertical win test
        board = common::new_board();
        common::set_marker(&mut board, 0, 0, common::mark_o());
        common::set_marker(&mut board, 1, 0, common::mark_o());
        common::set_marker(&mut board, 2, 0, common::mark_o());
        assert!(common::check_game_status(&board) == common::trophy_win());
        
        // Reset board for diagonal win test
        board = common::new_board();
        common::set_marker(&mut board, 0, 0, common::mark_x());
        common::set_marker(&mut board, 1, 1, common::mark_x());
        common::set_marker(&mut board, 2, 2, common::mark_x());
        assert!(common::check_game_status(&board) == common::trophy_win());
        
        // Reset board for reverse diagonal win test
        board = common::new_board();
        common::set_marker(&mut board, 0, 2, common::mark_o());
        common::set_marker(&mut board, 1, 1, common::mark_o());
        common::set_marker(&mut board, 2, 0, common::mark_o());
        assert!(common::check_game_status(&board) == common::trophy_win());
    }
    
    #[test]
    fun test_draw_condition() {
        let mut board = common::new_board();
        
        // Fill board without winner
        // X O X
        // O O X  
        // O X O
        common::set_marker(&mut board, 0, 0, common::mark_x());
        common::set_marker(&mut board, 0, 1, common::mark_o());
        common::set_marker(&mut board, 0, 2, common::mark_x());
        common::set_marker(&mut board, 1, 0, common::mark_o());
        common::set_marker(&mut board, 1, 1, common::mark_o());
        common::set_marker(&mut board, 1, 2, common::mark_x());
        common::set_marker(&mut board, 2, 0, common::mark_o());
        common::set_marker(&mut board, 2, 1, common::mark_x());
        common::set_marker(&mut board, 2, 2, common::mark_o());
        
        assert!(common::check_game_status(&board) == common::trophy_draw());
    }
    
    #[test]
    fun test_player_markers() {
        // Turn 0 should be X
        assert!(common::get_current_marker(0) == common::mark_x());
        assert!(common::get_next_marker(0) == common::mark_o());
        
        // Turn 1 should be O
        assert!(common::get_current_marker(1) == common::mark_o());
        assert!(common::get_next_marker(1) == common::mark_x());
        
        // Turn 2 should be X again
        assert!(common::get_current_marker(2) == common::mark_x());
        assert!(common::get_next_marker(2) == common::mark_o());
    }
}