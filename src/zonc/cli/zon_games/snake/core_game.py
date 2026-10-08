import curses
import time
import random
import threading
import math
import subprocess

# -----------------
# GLOBAL STATE
# -----------------
music_active = True
menu_music_active = True

# -----------------
# SOUND SYNTHESIZER
# -----------------
def generate_8bit_note(frequency, duration):
    """
    Generates a pure 8-bit square wave and plays it using aplay.
    """
    sample_rate = 8000
    num_samples = int(sample_rate * duration)
    data = bytearray()
    
    for i in range(num_samples):
        t = i / sample_rate
        # Square wave logic: values flip between 40 and -40
        val = 40 if math.sin(2 * math.pi * frequency * t) > 0 else -40
        data.append(int(val + 128))
        
    try:
        p = subprocess.Popen(['aplay', '-q', '-r', '8000', '-f', 'U8'], stdin=subprocess.PIPE)
        p.communicate(input=data)
    except:
        pass # Fail silently if aplay is missing

# -----------------
# MENU MUSIC BACKGROUND
# -----------------
def play_menu_music_loop():
    """
    Fast, frantic menu theme loop running on a separate thread.
    Upbeat arpeggio in A minor (A3, C4, E4, G4).
    """
    global menu_music_active
    # Higher notes for an energetic vibe: 220Hz (A3), 261Hz (C4), 329Hz (E4), 392Hz (G4)
    notes = [220, 261, 329, 392, 329, 261, 220, 329]
    note_duration = 0.12 # Double the speed of the gameplay music
    
    while menu_music_active:
        for note in notes:
            if not menu_music_active:
                break
            generate_8bit_note(note, note_duration)
            time.sleep(0.02) # Very tight pause for a frantic tempo

def start_menu_music():
    """Starts the fast menu music thread."""
    global menu_music_active
    menu_music_active = True
    threading.Thread(target=play_menu_music_loop, daemon=True).start()

def stop_menu_music():
    """Stops the menu music thread immediately."""
    global menu_music_active
    menu_music_active = False

# -----------------
# GAME MUSIC BACKGROUND
# -----------------
def play_background_music():
    """
    Background music loop running on a separate thread.
    Retro bassline in a minor scale.
    """
    global music_active
    notes = [110, 110, 130, 130, 146, 146, 165, 130] # A2, C3, D3, E3
    note_duration = 0.25
    
    while music_active:
        for note in notes:
            if not music_active:
                break
            generate_8bit_note(note, note_duration)
            time.sleep(0.05)

# -----------------
# GAME EFFECTS (SFX)
# -----------------
def play_eat_sfx():
    """
    Asynchronously plays the classic Mario coin jumping effect.
    """
    def fx():
        generate_8bit_note(523, 0.08)  # C5
        generate_8bit_note(1046, 0.15) # C6
        
    threading.Thread(target=fx, daemon=True).start()

def play_death_sfx():
    """
    Plays the iconic Sad Trombone sound effect when the player dies.
    Four descending mournful notes.
    """
    def fx():
        generate_8bit_note(330, 0.25)
        generate_8bit_note(311, 0.25)
        generate_8bit_note(294, 0.25)
        generate_8bit_note(247, 0.60) # Long final note
        
    threading.Thread(target=fx, daemon=True).start()

# -----------------
# GAME CORE LOOP
# -----------------
def start_game(stdscr):
    """
    Main execution loop of the Snake game.
    """
    global music_active
    music_active = True
    
    # Initialize terminal state for gameplay
    curses.curs_set(0)
    stdscr.nodelay(True)
    stdscr.keypad(True)
    
    # OPTIMIZACIÓN CRÍTICA: Desactivar dibujo de líneas nativo para evitar saltos de pantalla
    stdscr.idcok(False)
    stdscr.idlok(False)
    
    # Limpiamos con erase en vez de clear
    stdscr.erase()
    
    # Dimensions and positions
    HEIGHT, WIDTH = 20, 60
    snake = [[10, 15], [10, 14], [10, 13]]
    direction = curses.KEY_RIGHT
    food = [random.randint(1, HEIGHT-2), random.randint(1, WIDTH-2)]
    
    score = 0
    speed = 0.12
    
    # Start background thread for game music
    music_thread = threading.Thread(target=play_background_music, daemon=True)
    music_thread.start()
    
    # Render static borders
    try:
        for y in range(HEIGHT):
            for x in range(WIDTH):
                if y == 0 or y == HEIGHT-1 or x == 0 or x == WIDTH-1:
                    stdscr.addch(y, x, '#')
    except curses.error:
        pass

    paused = False

    while True:
        key = stdscr.getch()
        
        if key in [ord('q'), ord('Q')]:
            break

        if key == ord(' '):
            paused = not paused
            
            if not paused:
                try:
                    stdscr.addstr(HEIGHT // 2, 1, " " * (WIDTH - 2))
                    stdscr.addstr(HEIGHT // 2 + 1, 1, " " * (WIDTH - 2))
                except curses.error:
                    pass
            
        if paused:
            try:
                stdscr.addstr(HEIGHT // 2, (WIDTH - 11) // 2, " === PAUSE === ", curses.A_BLINK | curses.A_BOLD)
                stdscr.addstr(HEIGHT // 2 + 1, (WIDTH - 24) // 2, "[ SPACE BAR TO CONTINUE ]")
            except curses.error:
                pass
                
            stdscr.refresh()
            time.sleep(0.1)
            continue
        
        # Filter direction inputs to prevent 180-degree self-collisions
        if key in [curses.KEY_UP, curses.KEY_DOWN, curses.KEY_LEFT, curses.KEY_RIGHT]:
            if key == curses.KEY_UP and direction != curses.KEY_DOWN:
                direction = key
            elif key == curses.KEY_DOWN and direction != curses.KEY_UP:
                direction = key
            elif key == curses.KEY_LEFT and direction != curses.KEY_RIGHT:
                direction = key
            elif key == curses.KEY_RIGHT and direction != curses.KEY_LEFT:
                direction = key
                
        # Calculate new head position
        head = snake[0]
        new_head = [head[0], head[1]]
        
        if direction == curses.KEY_UP:
            new_head[0] -= 1
        elif direction == curses.KEY_DOWN:
            new_head[0] += 1
        elif direction == curses.KEY_LEFT:
            new_head[1] -= 1
        elif direction == curses.KEY_RIGHT:
            new_head[1] += 1
            
        snake.insert(0, new_head)
        
        # Handle food consumption
        if snake[0] == food:
            score += 10
            play_eat_sfx()
            speed = max(0.04, speed - 0.005) 
            
            while True:
                food = [random.randint(1, HEIGHT-2), random.randint(1, WIDTH-2)]
                if food not in snake:
                    break
        else:
            old_tail = snake.pop()
            try:
                stdscr.addch(old_tail[0], old_tail[1], ' ')
            except curses.error:
                pass
            
        # Collision validation: Wall hit
        if (snake[0][0] == 0 or snake[0][0] == HEIGHT-1 or 
            snake[0][1] == 0 or snake[0][1] == WIDTH-1):
            music_active = False
            play_death_sfx()
            time.sleep(1.5) 
            break
            
        # Collision validation: Self hit
        if snake[0] in snake[1:]:
            music_active = False
            play_death_sfx()
            time.sleep(1.5) 
            break
            
        # Render frame components de forma segura usando un bloque try/except
        try:
            stdscr.addch(food[0], food[1], '@', curses.A_BOLD)
            stdscr.addch(snake[0][0], snake[0][1], 'O', curses.A_BOLD)
            if len(snake) > 1:
                stdscr.addch(snake[1][0], snake[1][1], 'o')
                
            stdscr.addstr(HEIGHT, 0, f" Score: {score} | Q: Quit ")
        except curses.error:
            pass
            
        stdscr.refresh()
        time.sleep(speed)

    # Clean up and exit
    music_active = False
