import curses
from core_game import start_game, start_menu_music, stop_menu_music

# -----------------
# HOW TO PLAY SCREEN
# -----------------
def show_how_to_play(stdscr):
    """
    Displays the game controls and instructions to the player.
    """
    curses.curs_set(0)
    stdscr.nodelay(False) # Wait for keypress (blocking input)
    stdscr.clear()
    
    screen_height, screen_width = stdscr.getmaxyx()
    
    # Text lines for instructions
    title = "=== HOW TO PLAY ==="
    instructions = [
        "Use the ARROW KEYS to guide the snake.",
        "Eat the apples '@' to grow and gain points.",
        "Do not crash into the walls '#' or your own tail!",
        "",
        "CONTROLS:",
        "  [Arrow Keys] : Move Snake (Up, Down, Left, Right)",
        "  [Space Bar]  : Pause / Resume Game",
        "  [Q Key]      : Quit Gameplay",
        "",
        "[ Press ANY KEY to return to menu ]"
    ]
    
    # Calculate initial Y center offset
    start_y = max(0, (screen_height // 2) - (len(instructions) // 2))
    
    # Draw Title
    title_x = max(0, (screen_width - len(title)) // 2)
    stdscr.addstr(start_y - 2, title_x, title, curses.color_pair(1) | curses.A_BOLD)
    
    # Draw each instruction line centered
    for i, line in enumerate(instructions):
        line_x = max(0, (screen_width - len(line)) // 2)
        
        # Highlight the return prompt in yellow
        if "ANY KEY" in line:
            stdscr.addstr(start_y + i, line_x, line, curses.color_pair(2) | curses.A_BOLD)
        else:
            stdscr.addstr(start_y + i, line_x, line)
            
    stdscr.refresh()
    stdscr.getch() # Wait for any input to go back to the menu loop

# -----------------
# MENU SYSTEM
# -----------------
def run_menu(stdscr):
    """
    Controls the main menu loop of the Arcade Game.
    Displays options and routes to the game modules.
    """
    curses.curs_set(0)
    stdscr.nodelay(False) # Wait for input on the menu (blocking)
    stdscr.keypad(True)

    stdscr.idcok(False)
    stdscr.idlok(False)
    
    # Pre-defined color schemes
    curses.start_color()
    curses.init_pair(1, curses.COLOR_GREEN, curses.COLOR_BLACK)
    curses.init_pair(2, curses.COLOR_YELLOW, curses.COLOR_BLACK)

    start_menu_music()

    while True:
        stdscr.erase()
        
        # Determine terminal window dimensions dynamically
        screen_height, screen_width = stdscr.getmaxyx()
        
        # Design title and layout options
        title = "=== SNAKE CLI ARCADE ==="
        option_play = "[ PRESS 'ENTER' TO PLAY ]"
        option_how  = "[ PRESS 'H' FOR HOW TO PLAY ]"
        option_exit = "[ PRESS 'Q' TO QUIT ]"
        
        # Safely compute center positions
        title_x = max(0, (screen_width - len(title)) // 2)
        play_x = max(0, (screen_width - len(option_play)) // 2)
        how_x = max(0, (screen_width - len(option_how)) // 2)
        exit_x = max(0, (screen_width - len(option_exit)) // 2)
        center_y = screen_height // 2
        
        # Render menu elements
        try:
            stdscr.addstr(center_y - 3, title_x, title, curses.color_pair(1) | curses.A_BOLD)
            stdscr.addstr(center_y - 1, play_x, option_play, curses.color_pair(2))
            stdscr.addstr(center_y + 1, how_x, option_how)
            stdscr.addstr(center_y + 2, exit_x, option_exit)
            stdscr.refresh()
        
        except curses.error:
            pass
        
        # Wait for user routing inputs
        key = stdscr.getch()
        
        # Key validation routing
        if key in [10, 13]: # Enter or 'P' keys
            stop_menu_music()
            start_game(stdscr) # Launch the game core
            start_menu_music()

        elif key in [ord('h'), ord('H')]:
            show_how_to_play(stdscr) # Open the instructions screen
            
        elif key in [ord('q'), ord('Q')]:
            stop_menu_music()
            break # Terminate and close shell

# -----------------
# SYSTEM ENTRYPOINT
# -----------------
if __name__ == "__main__":
    curses.wrapper(run_menu)