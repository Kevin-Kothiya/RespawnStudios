global.next = false;
global.move_to_projectiles = false;
global.special_mechanic = false;
global.done = false;
global.pressed_w = false;
global.pressed_a = false;
global.pressed_d = false;
global.pressed_s = false;
global.pressed_shift = false;
global.clicked_mouse = false;
global.pressed_g = false;
global.line = 0;
global.skip_hold = 0;   // how long F has been held (in steps)
global.timer = 5 * game_get_speed(gamespeed_fps);


function Show_Controls(){
	if (obj_Player.tutorial == false){

		if (global.move_to_projectiles == false){
			WASD_Controls();
		}
		else if (global.move_to_projectiles && global.special_mechanic == false){
			Projectile_Controls()
		}
		else if (global.special_mechanic && global.done == false){
			Special_Mechanic_Controls();
		}
		else {
			obj_Player.tutorial = true;
		}
	}
}

function WASD_Controls(){
	// Welcoming the player
	if (global.next == false){
		Write_Text(100, 300, "Welcome to the Tutorial Level!");
		if (global.timer > 0){
			global.timer--;
		}
		if (global.timer <= 0){
			global.next = true;
			global.timer = 5 * game_get_speed(gamespeed_fps);
		}
	}
	// Telling the player to press w to jump
	else if (global.pressed_w == false){
		Write_Text(100, 300, "Press W or Space Bar to Jump");
		var check_key = keyboard_check_pressed(ord("W")) || keyboard_check_pressed(vk_space);
		if (check_key){
			global.pressed_w = true;
		}
	}
	// Telling the player to press a to move left
	else if (global.pressed_a == false){
		Write_Text(100, 300, "Press A to move Left");
		var check_key = keyboard_check_pressed(ord("A"));
		if (check_key){
			global.pressed_a = true;
		}
	}
	// Telling the player to press d to move right
	else if (global.pressed_d == false){
		Write_Text(100, 300, "Press D to move Right");
		var check_key = keyboard_check_pressed(ord("D"));
		if (check_key){
			global.pressed_d = true;
		}
	}
	else if (global.pressed_s == false){
		Write_Text(100, 300, "Press S or Ctrl to Crouch");
		var check_key = keyboard_check_pressed(ord("S")) || keyboard_check_pressed(vk_control);
		if (check_key){
			global.pressed_s = true;
		}
	}
	else if (global.pressed_shift == false){
		Write_Text(100, 300, "Hold Shift to Sprint");
		var check_key = keyboard_check_pressed(vk_shift);
		if (check_key){
			global.pressed_shift = true;
		}
	}
	else if (global.pressed_shift == true) {
		global.move_to_projectiles = true;
	}

}

function Projectile_Controls(){
	// Telling the player to left on their mouse to shoot
	if (global.clicked_mouse == false){
		Write_Text(100, 300, "Left Click on the mouse anywhere in the Room Screen to Shoot Bullets!");
		var check_click = mouse_check_button_pressed(mb_left);
		if (check_click){
			global.clicked_mouse = true;
		}
	}

	else if (global.pressed_g == false){
		var long_text = @"Press G to throw a Grenade at a Short Distance!
Hold G to throw the Grenade at a Further Distance

If the Mouse is to the Right Side of the Player, Grenade is thrown Right

If the Mouse is to the Left Side of the Player, Grenade is thrown Left
";
		Write_Text(100, 100, long_text);
		var check_key = keyboard_check_pressed(ord("G"));
		if (check_key){
			global.pressed_g = true;
		}
	}
	else if (global.pressed_g){
		global.special_mechanic = true;
	}
}

function Special_Mechanic_Controls(){
	if (global.line == 0){
		Write_Text(100, 100, "Now we will learn how to wall Jump");
		Count_Down_Timer();
	} else if (global.line == 1){
		Write_Text(100, 100, "First you need to get closer to the wall on your Left");
		Count_Down_Timer();
	} else if (global.line == 2){
		Write_Text(100, 100, "Then Press A and W at the Same Time\nOnce you touch the wall press W again.");
		Count_Down_Timer();
	} else if (global.line == 3){
		Write_Text(100, 100, "If it worked then Congratulations, you have Finished the Tutorial!");
		Count_Down_Timer();
	} else if (global.line == 4){
		Write_Text(100, 100, "Move all the way to the Right Side to Exit the Tutorial Level");
		Count_Down_Timer();
	} else {
		global.done = true;
	}

}

function Count_Down_Timer(){
	if (global.timer > 0){
		global.timer--;
	} else if (global.timer <= 0){
		global.line ++;
		Reset_Timer();
	}
}

function Reset_Timer(){
	if (global.timer <= 0){
		global.timer = 5 * game_get_speed(gamespeed_fps);
	}
}

function Write_Text(_x, _y, _text){
	// Same look as the dialogue box
	var pad = 20;
	var text_scale = 0.6;      // same text size as dialogue
	var title_scale = 0.75;    // same size as the speaker name
	var gap = 10;              // space between the title and the text
	var max_w = display_get_gui_width() - _x * 2 - pad * 2;

	draw_set_font(fnt_menu);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);

	// Measure the text so the box fits it
	var title = "TUTORIAL";
	var title_w = string_width(title) * title_scale;
	var title_h = string_height(title) * title_scale;
	var w = string_width_ext(_text, -1, max_w / text_scale) * text_scale;
	var h = string_height_ext(_text, -1, max_w / text_scale) * text_scale;

	var x1 = _x - pad;
	var y1 = _y - pad;
	var x2 = _x + max(w, title_w) + pad;
	var y2 = _y + title_h + gap + h + pad;

	// Dark background
	draw_set_alpha(0.95);
	draw_set_color(make_color_rgb(12, 28, 45));
	draw_rectangle(x1, y1, x2, y2, false);

	// Cyan border
	draw_set_alpha(1);
	draw_set_color(make_color_rgb(65, 210, 225));
	draw_rectangle(x1, y1, x2, y2, true);

	// Gold title
	draw_set_color(make_color_rgb(255, 205, 90));
	draw_text_transformed(_x, _y, title, title_scale, title_scale, 0);

	// White text (wraps automatically if a line is too long)
	draw_set_color(c_white);
	draw_text_ext_transformed(
		_x, _y + title_h + gap,
		_text,
		-1, max_w / text_scale,
		text_scale, text_scale, 0
	);

	// Reset drawing settings
	draw_set_color(c_white);
	draw_set_alpha(1);
}

/// Hold F to skip the tutorial. Drawn to the left of the gear icon.
function Skip_Tutorial_Prompt()
{
	// Hide it once the tutorial is finished
	if (obj_Player.tutorial) return;
	if (instance_exists(obj_ObjectiveManager)
	    && obj_ObjectiveManager.objective_id == "complete") return;

	var skip_time = 2 * game_get_speed(gamespeed_fps);   // seconds to hold F

	// Hold F to fill the bar, let go to reset it
	if (keyboard_check(ord("F")))
	{
		global.skip_hold = min(global.skip_hold + 1, skip_time);
	}
	else
	{
		global.skip_hold = 0;
	}

	// ----- Layout -----
	var gw = display_get_gui_width();
	var pad = 14;
	var text_scale = 0.6;
	var message = "Hold F to Skip the Tutorial";

	draw_set_font(fnt_menu);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);

	var text_w = string_width(message) * text_scale;
	var text_h = string_height(message) * text_scale;
	var bar_h = 10;
	var gap = 8;

	var box_w = text_w + pad * 2;
	var box_h = pad + text_h + gap + bar_h + pad;

	// The gear icon sits at (gw - 55, 55) with a radius of about 30
	var x2 = gw - 55 - 30 - 20;
	var x1 = x2 - box_w;
	var y1 = 55 - box_h / 2;
	var y2 = y1 + box_h;

	// Dark background
	draw_set_alpha(0.95);
	draw_set_color(make_color_rgb(12, 28, 45));
	draw_rectangle(x1, y1, x2, y2, false);

	// Cyan border
	draw_set_alpha(1);
	draw_set_color(make_color_rgb(65, 210, 225));
	draw_rectangle(x1, y1, x2, y2, true);

	// White text
	draw_set_color(c_white);
	draw_text_transformed(x1 + pad, y1 + pad, message, text_scale, text_scale, 0);

	// Loading bar under the text (only while F is held)
	if (global.skip_hold > 0)
	{
		var bx1 = x1 + pad;
		var bx2 = x2 - pad;
		var by1 = y1 + pad + text_h + gap;
		var by2 = by1 + bar_h;
		var fill_amount = global.skip_hold / skip_time;

		// Empty track
		draw_set_color(make_color_rgb(30, 60, 80));
		draw_rectangle(bx1, by1, bx2, by2, false);

		// Gold fill
		draw_set_color(make_color_rgb(255, 205, 90));
		draw_rectangle(bx1, by1, bx1 + (bx2 - bx1) * fill_amount, by2, false);

		// Cyan outline
		draw_set_color(make_color_rgb(65, 210, 225));
		draw_rectangle(bx1, by1, bx2, by2, true);
	}

	// Reset drawing settings
	draw_set_color(c_white);
	draw_set_alpha(1);

	// Bar is full: skip to the next room (same place the tutorial exit goes)
	if (global.skip_hold >= skip_time)
	{
		global.skip_hold = 0;
		global.vos_spawn_pending = true;
		global.vos_spawn_x = 95;
		global.vos_spawn_y = 400;
		room_goto(Test_Room);
	}
}
