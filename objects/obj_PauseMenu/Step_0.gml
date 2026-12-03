/// obj_PauseMenu - Step Event

var gw = display_get_gui_width();
var gh = display_get_gui_height();
var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

if (global.game_paused && audio_panel) {
    if (audio_ui_step(gw,gh,mx,my)) { audio_panel=false; play_click(); }
    exit;
}
if (global.game_paused && controls_panel) {
    var ck = min(1, (gw-32)/1000, (gh-32)/640);
    var bx = gw*0.5+350*ck, by = gh*0.5+260*ck;
    if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_enter) ||
        (mouse_check_button_pressed(mb_left) && point_in_rectangle(mx,my,bx,by,bx+120*ck,by+40*ck))) {
        controls_panel = false; play_click();
    }
    exit;
}
var inv_was_open = inventory_panel;
if (global.game_paused && inventory_panel) {
    if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(ord("I")) || keyboard_check_pressed(vk_enter)) {
        inventory_panel = false;
        if (inventory_direct) global.game_paused = false;
        inventory_direct = false;
        play_click();
    }
} else if (keyboard_check_pressed(ord("I"))) {
    inventory_direct = !global.game_paused;
    global.game_paused = true;
    inventory_panel = true;
    play_click();
}
// Gear icon position in GUI coordinates.
var gear_x = gw - 55;
var gear_y = 55;
var over_gear = point_distance(mx, my, gear_x, gear_y) <= 30;

// ESC or clicking the gear toggles the pause menu.
if (!inv_was_open && !inventory_panel && !keyboard_check_pressed(ord("I")) && !keyboard_check_pressed(vk_enter) && (keyboard_check_pressed(vk_escape)
    || (mouse_check_button_pressed(mb_left) && over_gear)))
{
    global.game_paused = !global.game_paused;
    pause_selected = 0;
	play_click();
}

if (global.game_paused && !inventory_panel && !inv_was_open)
{
    var pk = min(1, (gw-32)/520, (gh-32)/650);
    var start_y = gh * 0.5 - 190*pk;
    var hovered = -1;

    // Determine which button is under the mouse.
    for (var i = 0; i < array_length(pause_labels); i++)
    {
        var bx = gw * 0.5 - pause_btn_w * pk * 0.5;
        var by = start_y + i * (pause_btn_h + pause_btn_gap)*pk;

        if (mx >= bx && mx <= bx + pause_btn_w*pk
            && my >= by && my <= by + pause_btn_h*pk)
        {
            hovered = i;
            break;
        }
    }

    // Keyboard selection.
    if (keyboard_check_pressed(vk_down)
        || keyboard_check_pressed(ord("S")))
    {
        pause_selected = (pause_selected + 1) mod array_length(pause_labels);
    }

    if (keyboard_check_pressed(vk_up)
        || keyboard_check_pressed(ord("W")))
    {
        pause_selected = (pause_selected + array_length(pause_labels) - 1)
                       mod array_length(pause_labels);
    }

    // Mouse hover selection, only when mouse has moved.
    if ((mx != last_mouse_x || my != last_mouse_y) && hovered != -1)
    {
        pause_selected = hovered;
    }

    var chosen = -1;

    if (mouse_check_button_pressed(mb_left) && hovered != -1)
    {
        chosen = hovered;
    }

    if (keyboard_check_pressed(vk_enter)
        || keyboard_check_pressed(vk_space))
    {
        chosen = pause_selected;
    }

    if (chosen != -1)
    {
		play_click();
		switch (chosen)
        {
            case 0: // RESUME
                global.game_paused = false;
                break;

            case 1: // SAVE GAME
                if (save_progress(pause_player_health))
                {
                    save_msg = "GAME SAVED";
                }
                else
                {
                    save_msg = "COULD NOT SAVE";
                }
                save_msg_timer = 120;
                break;

            case 2: // OPTIONS
                audio_panel=true; audio_selected=0; audio_drag=-1;
                break;

            case 3: // INVENTORY
                inventory_panel = true;
                inventory_direct = false;
                break;
            case 4: // CONTROLS
                controls_panel = true;
                break;
            case 5: // RESTART LEVEL
                global.game_paused = false;
                if (pause_world_frozen) { instance_activate_all(); pause_world_frozen = false; }
                global.load_pending = false;
                if (global.level_start_room == room) {
                    global.vos_spawn_pending = true;
                    global.vos_spawn_x = global.level_start_x;
                    global.vos_spawn_y = global.level_start_y;
                }
                room_restart();
                exit;
            case 6: // MAIN MENU
                global.game_paused = false;
                if (pause_world_frozen)
                {
                    instance_activate_all();
                    pause_world_frozen = false;
                }
                room_goto(Main_Menu);
                exit;

            case 7: // QUIT GAME
                game_end();
                exit;
        }
    }
}

last_mouse_x = mx;
last_mouse_y = my;

// "GAME SAVED" message countdown
if (save_msg_timer > 0)
{
    save_msg_timer--;
}

// ==========================================================
// CENTRALIZED PAUSE: freeze/unfreeze gameplay instances ONCE.
// ==========================================================
if (global.game_paused && !pause_world_frozen)
{
	// Remember the player's health: deactivated instances can't be read,
    // and the SAVE GAME button needs it.
    if (instance_exists(obj_Player))
    {
        pause_player_health = obj_Player.player_health;
        var p = instance_find(obj_Player,0);
        inv_hp = p.player_health; inv_gears = p.player_gears;
        pause_stats = ["Health: " + string(p.player_health) + " / 100", "Gears: " + string(p.player_gears), "Armor: Unequipped", "Weapon: " + (p.weapon_mode == 0 ? "Rifle" : "Energy blade"), "Rifle damage: " + string(p.player_dps), "Melee damage: " + string(p.melee_damage), "Walk speed: " + string(p.walk_speed), "Sprint speed: " + string(p.sprint_speed), "Crouch speed: " + string(p.crouch_speed)];
    }
    // Capture the LAST fully rendered gameplay frame BEFORE freezing.
    // This surface is drawn by Draw GUI while gameplay is deactivated.
    if (surface_exists(application_surface))
    {
        var sw = surface_get_width(application_surface);
        var sh = surface_get_height(application_surface);

        if (surface_exists(pause_frame))
        {
            surface_free(pause_frame);
        }

        pause_frame = surface_create(sw, sh);
        surface_copy(pause_frame, 0, 0, application_surface);
    }

    // Freeze player, enemies, bullets, gravity, alarms, etc.
    // 'true' keeps this pause controller active.
	stop_footsteps();
    instance_deactivate_all(true);

    // Keep F11 working while the rest of the room is paused.
    // This object is the F11 controller from your existing project.
    instance_activate_object(obj_FullScreenController);

    pause_world_frozen = true;
}
else if (!global.game_paused && pause_world_frozen)
{
    // Resume all gameplay instances.
    instance_activate_all();
    pause_world_frozen = false;
}
