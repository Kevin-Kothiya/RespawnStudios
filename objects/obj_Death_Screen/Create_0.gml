// Make sure nothing is left paused from the level
global.game_paused = false;

// Silence on the death screen
stop_music();

// If this room is run directly (testing), fall back to the first level
if (global.death_room == noone)
{
    global.death_room = Tutorial_Level;
}

// Button names
labels = ["RESTART LEVEL", "MAIN MENU", "QUIT GAME"];
selected = 0;

// Button layout (GUI pixels)
btn_w = 420;
btn_h = 64;
btn_gap = 20;

// Mouse navigation
last_mouse_x = -10000;
last_mouse_y = -10000;

// Short delay so a click or key from the moment of death
// can't press a button by accident (30 steps = 0.5 seconds)
input_delay = 30;