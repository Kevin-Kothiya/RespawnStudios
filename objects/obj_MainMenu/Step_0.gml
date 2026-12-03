
/// obj_MainMenu - Step Event

if (menu_panel == 0) {

    // Check whether the mouse is over a button
    var mouse_hit = -1;

    var half_w = sprite_get_width(spr_menu_button) * menu_scale * 0.5;
    var half_h = sprite_get_height(spr_menu_button) * menu_scale * 0.5;

    for (var i = 0; i < button_count; i++) {

        var cy = menu_top + i * menu_gap;

        if (mouse_x >= menu_x - half_w &&
            mouse_x <= menu_x + half_w &&
            mouse_y >= cy - half_h &&
            mouse_y <= cy + half_h) {

            mouse_hit = i;
            break;
        }
    }

    // Mouse hover selects a button
    if (mouse_x != last_mouse_x || mouse_y != last_mouse_y) {
        selected = mouse_hit;
    }

    // Down Arrow or S
    if (keyboard_check_pressed(vk_down) ||
        keyboard_check_pressed(ord("S"))) {

        if (selected < 0) {
            selected = 0;
        } else {
            selected = (selected + 1) mod button_count;
        }
    }

    // Up Arrow or W
    if (keyboard_check_pressed(vk_up) ||
        keyboard_check_pressed(ord("W"))) {

        if (selected < 0) {
            selected = button_count - 1;
        } else {
            selected = (selected + button_count - 1) mod button_count;
        }
    }

    // Enter or Space activates selected button
    var activate = keyboard_check_pressed(vk_enter) ||
                   keyboard_check_pressed(vk_space);

    // Mouse click
    if (mouse_check_button_pressed(mb_left)) {

        activate = (mouse_hit >= 0);

        if (mouse_hit >= 0) {
            selected = mouse_hit;
        }
    }

    // Button actions
    if (activate && selected >= 0) {
		
		play_click();

        switch (selected) {

            case 0: // START
                menu_panel = 4;
				level_selected = 0;
				break;

            case 1: // CONTINUE
                // Load the saved game, or show "No saved game" if there isn't one
                if (!load_progress()) {
                    menu_panel = 3;
                }
                break;

            case 2: // OPTIONS
                menu_panel = 1; audio_selected=0; audio_drag=-1;
                break;

            case 3: // CREDITS
                menu_panel = 2;
                break;

            case 4: // QUIT
                game_end();
                break;
        }
    }

} else if (menu_panel == 4) {

    // LEVEL SELECT

    // Navigate with W/S or arrow keys
    if (keyboard_check_pressed(vk_down) ||
        keyboard_check_pressed(ord("S"))) {

        level_selected = (level_selected + 1) mod level_count;
    }

    if (keyboard_check_pressed(vk_up) ||
        keyboard_check_pressed(ord("W"))) {

        level_selected =
            (level_selected + level_count - 1) mod level_count;
    }

    // Mouse selection
    var level_gap = 65;
    var level_start_y = room_height * 0.48;

    for (var i = 0; i < level_count; i++) {

        var button_y = level_start_y + i * level_gap;

        if (mouse_x >= room_width * 0.25 &&
            mouse_x <= room_width * 0.75 &&
            mouse_y >= button_y - 25 &&
            mouse_y <= button_y + 25) {

            level_selected = i;

            if (mouse_check_button_pressed(mb_left)) {
                play_click();
                switch (level_selected) {
                    case 0:
                        room_goto(rm_IntroCutScene);
                        break;

                    case 1:
                        room_goto(Mechanics_Test);
                        break;
                }
            }
        }
    }

    // Enter or Space to start selected level
    if (keyboard_check_pressed(vk_enter) ||
        keyboard_check_pressed(vk_space)) {
        play_click();

        switch (level_selected) {

            case 0:
                room_goto(rm_IntroCutScene);
                break;

            case 1:
                room_goto(Mechanics_Test);
                break;
        }
    }

    // Escape returns to main menu
    if (keyboard_check_pressed(vk_escape)) {
        menu_panel = 0;
    }

} else if (menu_panel == 1) {
    if (keyboard_check_pressed(ord("F"))) window_set_fullscreen(!window_get_fullscreen());
    if (audio_ui_step(room_width,room_height,mouse_x,mouse_y)) { menu_panel=0; play_click(); }
} else {

    // Existing Options screen
    if (menu_panel == 1 &&
        keyboard_check_pressed(ord("F"))) {

        window_set_fullscreen(!window_get_fullscreen());
    }

    // Return to main menu
    if (keyboard_check_pressed(vk_escape) ||
        keyboard_check_pressed(vk_enter) ||
        mouse_check_button_pressed(mb_left)) {

        menu_panel = 0;
    }
}

// Save mouse position
last_mouse_x = mouse_x;
last_mouse_y = mouse_y;

// Smooth glow transition
for (var j = 0; j < button_count; j++) {

    var target = (j == selected && menu_panel == 0) ? 1 : 0;

    glow[j] = lerp(glow[j], target, 0.22);

    if (abs(glow[j] - target) < 0.005) {
        glow[j] = target;
    }
}
