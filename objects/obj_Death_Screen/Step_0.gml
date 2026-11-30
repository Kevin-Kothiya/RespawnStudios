var gw = display_get_gui_width();
var gh = display_get_gui_height();
var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

var count = array_length(labels);
var start_y = gh * 0.5 - 40;

// Wait a moment before accepting input
if (input_delay > 0)
{
    input_delay--;
    last_mouse_x = mx;
    last_mouse_y = my;
    exit;
}

// Which button is under the mouse?
var hovered = -1;
for (var i = 0; i < count; i++)
{
    var bx = gw * 0.5 - btn_w * 0.5;
    var by = start_y + i * (btn_h + btn_gap);

    if (mx >= bx && mx <= bx + btn_w && my >= by && my <= by + btn_h)
    {
        hovered = i;
        break;
    }
}

// Keyboard selection (W/S or Up/Down)
if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")))
{
    selected = (selected + 1) mod count;
}
if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W")))
{
    selected = (selected + count - 1) mod count;
}

// Mouse hover selects, only when the mouse has moved
if ((mx != last_mouse_x || my != last_mouse_y) && hovered != -1)
{
    selected = hovered;
}

// Choose with click, Enter, or Space
var chosen = -1;

if (mouse_check_button_pressed(mb_left) && hovered != -1)
{
    chosen = hovered;
	play_click();
}
if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space))
{
    chosen = selected;
	play_click();
}

switch (chosen)
{
    case 0: // RESTART LEVEL (from the beginning, full health)
        // Spawn where the player began that level
        if (global.level_start_room == global.death_room)
        {
            global.vos_spawn_pending = true;
            global.vos_spawn_x = global.level_start_x;
            global.vos_spawn_y = global.level_start_y;
        }
        room_goto(global.death_room);
        exit;

    case 1: // MAIN MENU
        room_goto(Main_Menu);
        exit;

    case 2: // QUIT GAME
        game_end();
        exit;
}

last_mouse_x = mx;
last_mouse_y = my;