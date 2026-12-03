/// @description Player functions
// Detect damage from any source, including environmental hazards.
if (!(variable_global_exists("game_paused") && global.game_paused)) {
    rig_hit_timer = max(0, rig_hit_timer - 1);
    if (player_health < rig_previous_health) rig_hit_timer = rig_hit_duration;
    rig_previous_health = player_health;
}
// Death check. This is first so it runs even when later code exits early.
player_death();
if (player_health <= 0) exit;

/// Stop player controls after tutorial completion

if (instance_exists(obj_ObjectiveManager))
{
    if (obj_ObjectiveManager.objective_id == "complete")
    {
		stop_footsteps();
        exit;
    }
}



player_movement();
player_footsteps();
player_wall_jump();
player_coin_collection();
player_shooting();
player_grenade();
player_climb();
player_damage();
player_melee();

// JUMP ANIMATION

// Check if Vector is on the ground
var grounded_after_move =
    place_meeting(x, y + 1, obj_Platform)
    || place_meeting(x, y + 1, par_Enemy);

// Only use the jump sprite when airborne
if (!grounded_after_move)
{
    if (sprite_index != spr_Vector_Jump)
    {
        sprite_index = spr_Vector_Jump;
    }

    // Control the jump animation manually
    image_speed = 0;

    if (v_speed < -9)
    {
        image_index = 1; // Takeoff
    }
    else if (v_speed < -5)
    {
        image_index = 2; // Rising
    }
    else if (v_speed < -1)
    {
        image_index = 3; // Near apex
    }
    else if (v_speed < 2)
    {
        image_index = 4; // Apex
    }
    else
    {
        image_index = 5; // Falling
    }
}

