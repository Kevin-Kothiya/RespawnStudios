function player_shooting(){
    if (variable_global_exists("game_paused") && global.game_paused) return;
    if (variable_global_exists("dialogue_active") && global.dialogue_active) return;
    if (melee_attack_timer <= 0) {
        if (keyboard_check_pressed(ord("1"))) weapon_mode = 0;
        if (keyboard_check_pressed(ord("2"))) weapon_mode = 1;
        if (keyboard_check_pressed(ord("Q"))) weapon_mode = 1 - weapon_mode;
        if (keyboard_check_pressed(ord("J"))) weapon_mode = 1;
    }
    rifle_recoil = max(0, rifle_recoil - 1);
    var center_x = (bbox_left + bbox_right) / 2;
    var center_y = (bbox_top + bbox_bottom) / 2;
    var half_w = (bbox_right - bbox_left) / 2;
    var half_h = (bbox_bottom - bbox_top) / 2;
    if (mouse_x > center_x) facing_dir = 1;
    else if (mouse_x < center_x) facing_dir = -1;
    if (melee_attack_timer > 0) facing_dir = melee_face;
    rifle_face = facing_dir;
    rig_running = (sprite_index == spr_Vector_Walk || is_crouching) && abs(h_speed) > 0.01;
    rig_gait_blend = lerp(rig_gait_blend, is_sprinting && rig_running ? 1 : 0, 0.12);
    var airborne_rifle = sprite_index == spr_Vector_Jump && weapon_mode == 0 && !is_crouching;
    rifle_idle = sprite_index == spr_Vector_Idle || sprite_index == spr_Vector_Walk || is_crouching || airborne_rifle;
    if (rig_running && abs(h_speed) > 0) {
        rig_gait_dir = sign(h_speed) * rifle_face;
        var gait_rate = is_crouching ? 300 : lerp(540, 810, rig_gait_blend);
        rig_run_phase = (rig_run_phase + gait_rate / game_get_speed(gamespeed_fps)) mod 360;
    } else if (!rig_running) {
        rig_run_phase = 0;
    }
    var aim_dir = point_direction(center_x, center_y, mouse_x, mouse_y);
    var dx = lengthdir_x(1, aim_dir);
    var dy = lengthdir_y(1, aim_dir);
    var dist_x = abs(dx) > 0.0001 ? half_w / abs(dx) : 99999;
    var dist_y = abs(dy) > 0.0001 ? half_h / abs(dy) : 99999;
    var bullet_w = sprite_get_width(object_get_sprite(obj_Bullet));
    var spawn_dist = min(dist_x, dist_y) + bullet_w / 2 + 4;
    var spawn_x = center_x + dx * spawn_dist;
    var spawn_y = center_y + dy * spawn_dist;
    if (rifle_idle) {
        rig_breath = rig_breath_amount * sin(current_time * 2 * pi / (1000 * rig_breath_period));
        if (airborne_rifle) rig_breath = 0;
        else if (rig_running) rig_breath = lerp(0.65, 1.8, rig_gait_blend) * (0.5 - 0.5 * dcos(rig_run_phase * 2));
        var sc = rifle_art_scale;
        var foot = bbox_bottom + 1;
        var waist_y = foot - (137 - (is_crouching ? rig_crouch_drop : 0)) * sc;
        var torso_y = waist_y - 126 * sc - rig_breath;
        rifle_shoulder_x = center_x + rifle_face * (25 - 70) * sc;
        rifle_shoulder_y = torso_y + 51 * sc;
        aim_dir = point_direction(rifle_shoulder_x, rifle_shoulder_y, mouse_x, mouse_y);
        rifle_aim = aim_dir;
        var muzzle_dist = 258 * sc - rifle_recoil * 0.35;
        rifle_muzzle_x = rifle_shoulder_x + lengthdir_x(muzzle_dist, aim_dir) + lengthdir_x(7 * rifle_face * sc, aim_dir - 90);
        rifle_muzzle_y = rifle_shoulder_y + lengthdir_y(muzzle_dist, aim_dir) + lengthdir_y(7 * rifle_face * sc, aim_dir - 90);
        spawn_x = rifle_muzzle_x + lengthdir_x(bullet_w / 2 + 2, aim_dir);
        spawn_y = rifle_muzzle_y + lengthdir_y(bullet_w / 2 + 2, aim_dir);
    }
    if (weapon_mode == 0 && melee_attack_timer <= 0 && (keyboard_check_pressed(ord("K")) || mouse_check_button_pressed(mb_left))) {
        rifle_recoil = 8;
        var bullet = instance_create_layer(spawn_x, spawn_y, layer, obj_Bullet);
        bullet.direction = aim_dir;
        bullet.image_angle = aim_dir;
        bullet.speed = 10;
        play_laser();
    }
}

function player_grenade(){
    // Charge while G is held
    if (keyboard_check(ord("G"))) {
        grenade_charge = min(grenade_charge + 1, grenade_charge_max);
    }

    // Throw on release
    if (keyboard_check_released(ord("G"))) {
        var center_x = x + sprite_width / 2;
        var dir      = (mouse_x >= center_x) ? 1 : -1;
        var gren_power    = grenade_charge / grenade_charge_max;   // 0 to 1

        var spawn_x = center_x + dir * (sprite_width / 2 + 10);
        var spawn_y = y + sprite_height * 0.25;               // roughly shoulder height

        var g = instance_create_layer(spawn_x, spawn_y, layer, obj_Grenade);
        g.h_speed = dir * lerp(grenade_min_speed, grenade_max_speed, gren_power);
        g.v_speed = lerp(-8, -14, gren_power);                     // upward toss, stronger when charged

        grenade_charge = 0;
    }
}