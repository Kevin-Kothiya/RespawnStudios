
// ========================================
// PAUSE HANDLING
// ========================================

if (!variable_global_exists("game_paused"))
{
    global.game_paused = false;
}

if (global.game_paused)
{
    exit;
}

// ========================================
// RECOIL RECOVERY
// ========================================

if (enemy_rig_enabled)
{
    enemy_recoil = lerp(
        enemy_recoil,
        0,
        enemy_recoil_recovery
    );
}

// ========================================
// EXISTING ENEMY BEHAVIOUR
// ========================================

enemy_ai();
enemy_gravity();
enemy_movement();

// ========================================
// MODULAR ANIMATION
// ========================================

if (enemy_rig_enabled)
{
    // Detect actual horizontal movement
    var movement_x = x - enemy_previous_x;

    enemy_is_moving = abs(movement_x) > 0.01;

    enemy_previous_x = x;

    // Advance running animation
    if (enemy_is_moving)
    {
        enemy_run_frame += enemy_run_fps
            / game_get_speed(gamespeed_fps);

        enemy_run_frame = enemy_run_frame
            mod max(1, sprite_get_number(enemy_spr_run));
    }
    else
    {
        enemy_run_frame = 0;
    }

    // Face movement direction when not targeting
    if (!enemy_has_target)
    {
        if (enemy_is_moving)
        {
            enemy_face = sign(movement_x);
        }
    }

    if (object_index == obj_EnemyHeavy || object_index == obj_Enemy || object_index == obj_Enemy_1)
    {
        var head_target = 0;
        if (enemy_has_target && instance_exists(obj_Player))
        {
            var nx = (bbox_left + bbox_right) * 0.5 + enemy_face * enemy_neck_offset_x;
            var ny = bbox_bottom + enemy_neck_offset_y;
            var tx = (obj_Player.bbox_left + obj_Player.bbox_right) * 0.5;
            var ty = (obj_Player.bbox_top + obj_Player.bbox_bottom) * 0.5;
            var a = point_direction(0, 0, (tx - nx) * enemy_face, ty - ny);
            head_target = clamp(angle_difference(a, 0), -enemy_head_max_angle, enemy_head_max_angle);
        }
        enemy_head_angle = lerp(enemy_head_angle, head_target, enemy_aim_speed);
    }
    else
    // Head follows the rifle
    enemy_head_angle = clamp(
        enemy_aim * enemy_head_aim_multiplier,
        -enemy_head_max_angle,
        enemy_head_max_angle
    );
}
