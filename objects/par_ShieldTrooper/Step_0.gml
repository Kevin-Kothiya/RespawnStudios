
/// par_ShieldTrooper - Step Event

if (global.game_paused) exit;
var anim_previous_x = x;

// ========================================
// DEATH
// ========================================

if (enemy_health <= 0) {
    instance_destroy();
    exit;
}

// ========================================
// FIND PLAYER
// ========================================

if (!instance_exists(obj_Player)) {
    enemy_h_speed = 0;
    enemy_gravity();
    enemy_movement();
    exit;
}

var player = instance_nearest(x, y, obj_Player);

var dx = player.x - x;
var distance_to_player = abs(dx);

if (dx > 0) {
    facing_dir = 1;
} else if (dx < 0) {
    facing_dir = -1;
}

// ========================================
// GROUND AND COOLDOWNS
// ========================================

var grounded = place_meeting(
    x, y + 1, obj_Platform
);

if (special_cooldown > 0) {
    special_cooldown--;
}

if (grapple_cooldown > 0) {
    grapple_cooldown--;
}

// ========================================
// LINE OF SIGHT
// ========================================

var has_line_of_sight = (
    collision_line(
        x,
        y,
        player.x,
        player.y,
        obj_Platform,
        false,
        true
    ) == noone
);

// ========================================
// PHASE 1 - SHIELD INTACT
// ========================================

if (!shield_broken) {

    enemy_move_speed = shielded_speed;

    if (object_index == obj_ShieldTrooper_Melee) {
        // Continue approaching until touching the player
        if (!place_meeting(x, y, obj_Player)) {
            enemy_h_speed = facing_dir * enemy_move_speed;
        } else {
            enemy_h_speed = 0;
        }
    } else {
        // Preserve ranged trooper behaviour
        if (distance_to_player > preferred_distance) {
            enemy_h_speed = facing_dir * enemy_move_speed;
        } else {
            enemy_h_speed = 0;
        }
    }

// ========================================
// PHASE 2 - MELEE TROOPER
// ========================================

} else if (
    object_index == obj_ShieldTrooper_Melee
) {

    enemy_move_speed = melee_speed;

    // Cooldowns and decision timing
    if (melee_dodge_cooldown > 0) {
        melee_dodge_cooldown--;
    }

    if (melee_platform_jump_cooldown > 0) {
        melee_platform_jump_cooldown--;
    }

    if (melee_decision_timer > 0) {
        melee_decision_timer--;
    }

    var player_above =
        player.bbox_bottom < bbox_top - 12;

    // ====================================
    // LUNGE PREPARATION
    // ====================================

    if (lunge_preparing) {

        enemy_h_speed = 0;
        lunge_windup--;

        if (lunge_windup <= 0) {

            lunge_preparing = false;

            enemy_h_speed =
                lunge_direction * melee_jump_speed;

            enemy_v_speed = melee_jump_force;

            lunge_timer = ceil(
                melee_lunge_active_distance /
                max(0.1, melee_jump_speed)
            );

            special_cooldown =
                special_cooldown_max;
        }

    // ====================================
    // CONTINUE LUNGE
    // ====================================

    } else if (lunge_timer > 0) {

        enemy_h_speed =
            lunge_direction * melee_jump_speed;

        lunge_timer--;

    // ====================================
    // CONTINUE DODGE
    // ====================================

    } else if (melee_dodge_timer > 0) {

        enemy_h_speed =
            melee_dodge_direction * melee_dodge_speed;

        melee_dodge_timer--;

    // ====================================
    // CONTINUE PLATFORM JUMP
    // ====================================

    } else if (
        melee_platform_jump_timer > 0 &&
        !grounded
    ) {

        enemy_h_speed =
            melee_platform_jump_dir *
            melee_platform_jump_speed;

        melee_platform_jump_timer--;

    // ====================================
    // NORMAL AI DECISIONS
    // ====================================

    } else {

        melee_platform_jump_timer = 0;

        // Chase player
        if (distance_to_player > 30) {
            enemy_h_speed =
                facing_dir * melee_speed;
        } else {
            enemy_h_speed = 0;
        }

        // ====================================
        // AUTOMATIC PLATFORM PURSUIT
        // ====================================

        var started_platform_jump = false;

        if (
            grounded &&
            player_above &&
            melee_platform_jump_cooldown <= 0
        ) {

            var jump_dir = facing_dir;
            var feet = bbox_bottom;

            var body_height =
                bbox_bottom - bbox_top;

            var front = (jump_dir > 0)
                ? bbox_right : bbox_left;

            var jump_v =
                abs(melee_platform_jump_force);

            var max_rise = min(
                melee_platform_jump_max_rise,
                jump_v * jump_v /
                (2 * max(0.01, enemy_grav)) - 4
            );

            // Search for reachable landing surfaces
            for (
                var rise = 24;
                rise <= max_rise &&
                !started_platform_jump;
                rise += 12
            ) {

                var discriminant =
                    jump_v * jump_v -
                    2 * enemy_grav * rise;

                if (discriminant < 0) {
                    break;
                }

                var flight_frames =
                    (jump_v + sqrt(discriminant)) /
                    enemy_grav;

                var reach = min(
                    melee_platform_jump_range,
                    melee_platform_jump_speed *
                    flight_frames * 0.8
                );

                for (
                    var offset = 24;
                    offset <= reach;
                    offset += 12
                ) {

                    var land_x =
                        front + jump_dir * offset;

                    var land_y =
                        feet - rise;

                    if (
                        position_meeting(
                            land_x,
                            land_y + 3,
                            obj_Platform
                        ) &&
                        !position_meeting(
                            land_x,
                            land_y - 5,
                            obj_Platform
                        ) &&
                        !position_meeting(
                            land_x,
                            land_y - body_height,
                            obj_Platform
                        )
                    ) {

                        enemy_v_speed =
                            melee_platform_jump_force;

                        enemy_h_speed =
                            jump_dir *
                            melee_platform_jump_speed;

                        melee_platform_jump_dir =
                            jump_dir;

                        melee_platform_jump_timer =
                            ceil(flight_frames);

                        melee_platform_jump_cooldown =
                            melee_platform_jump_cooldown_max;

                        started_platform_jump = true;
                        break;
                    }
                }
            }
        }

        // ====================================
        // EVASIVE JUMP
        // ====================================

        if (
            !started_platform_jump &&
            grounded &&
            melee_decision_timer <= 0 &&
            melee_dodge_cooldown <= 0 &&
            distance_to_player < 170 &&
            irandom(99) < melee_dodge_chance
        ) {

            var dodge_dir = -facing_dir;

            var edge_x = (dodge_dir > 0)
                ? bbox_right : bbox_left;

            // Avoid walls and unsupported edges
            if (
                !place_meeting(
                    x + dodge_dir * 12,
                    y,
                    obj_Platform
                ) &&
                position_meeting(
                    edge_x + dodge_dir * 20,
                    bbox_bottom + 3,
                    obj_Platform
                )
            ) {

                melee_dodge_direction = dodge_dir;
                melee_dodge_timer = 12;

                enemy_h_speed =
                    dodge_dir * melee_dodge_speed;

                enemy_v_speed =
                    melee_dodge_jump_force;

                melee_dodge_cooldown =
                    melee_dodge_cooldown_max;
            }
        }

        // ====================================
        // VARIABLE LUNGE ATTACKS
        // ====================================

        if (
            !started_platform_jump &&
            melee_dodge_timer <= 0 &&
            grounded &&
            special_cooldown <= 0 &&
            distance_to_player >=
                melee_lunge_min_range &&
            distance_to_player <=
                melee_lunge_max_range
        ) {

            // Randomly select a lunge variation
            var variation = irandom(2);

            if (variation == 0) {

                melee_lunge_active_distance =
                    melee_short_lunge;

                lunge_windup =
                    melee_lunge_windup_short;

            } else if (variation == 1) {

                melee_lunge_active_distance =
                    melee_medium_lunge;

                lunge_windup =
                    melee_lunge_windup_medium;

            } else {

                melee_lunge_active_distance =
                    melee_long_lunge;

                lunge_windup =
                    melee_lunge_windup_long;
            }

            lunge_preparing = true;
            lunge_direction = facing_dir;
            enemy_h_speed = 0;
        }

        // Reset decision timer
        if (melee_decision_timer <= 0) {
            melee_decision_timer =
                melee_decision_interval;
        }
    }

// ========================================
// PHASE 2 - RANGED TROOPER
// ========================================

} else if (
    object_index == obj_ShieldTrooper_Ranged
) {

    enemy_move_speed = ranged_speed;

    // ====================================
    // ACTIVE GRAPPLE MOVEMENT
    // ====================================

    if (is_grappling) {

        if (!instance_exists(grapple_target)) {

            is_grappling = false;
            grapple_target = noone;

        } else {

            grapple_timer--;

            var remaining = point_distance(
                x,
                y,
                grapple_dest_x,
                grapple_dest_y
            );

            if (remaining <= grapple_speed) {

                x = grapple_dest_x;
                y = grapple_dest_y;

                is_grappling = false;
                grapple_target = noone;

                enemy_h_speed = 0;
                enemy_v_speed = 0;

            } else if (grapple_timer <= 0) {

                is_grappling = false;
                grapple_target = noone;

                enemy_h_speed = 0;
                enemy_v_speed = 0;

            } else {

                var dir = point_direction(
                    x,
                    y,
                    grapple_dest_x,
                    grapple_dest_y
                );

                var next_x =
                    x + lengthdir_x(
                        grapple_speed, dir
                    );

                var next_y =
                    y + lengthdir_y(
                        grapple_speed, dir
                    );

                if (!place_meeting(
                    next_x,
                    next_y,
                    obj_Platform
                )) {

                    x = next_x;
                    y = next_y;

                } else {

                    is_grappling = false;
                    grapple_target = noone;
                }

                enemy_h_speed = 0;
                enemy_v_speed = 0;
            }
        }
    }

    // ====================================
    // FIND A GRAPPLE POINT
    // ====================================

    if (
        !is_grappling &&
        grapple_enabled &&
        grapple_cooldown <= 0 &&
        grounded &&
        !has_line_of_sight &&
        instance_exists(obj_EnemyGrapplePoint)
    ) {

        var best_point = noone;
        var best_distance = 999999;
        var best_x = x;
        var best_y = y;

        var count = instance_number(
            obj_EnemyGrapplePoint
        );

        for (var i = 0; i < count; i++) {

            var point = instance_find(
                obj_EnemyGrapplePoint, i
            );

            var dist = point_distance(
                x,
                y,
                point.x,
                point.y
            );

            if (
                dist <= grapple_max_range &&
                dist <= point.grapple_range &&
                point.y < y - grapple_min_height
            ) {

                var landing_platform =
                    collision_line(
                        point.x,
                        point.y,
                        point.x,
                        point.y + 160,
                        obj_Platform,
                        false,
                        true
                    );

                if (landing_platform != noone) {

                    var feet_offset =
                        bbox_bottom - y;

                    var dest_x = point.x;

                    var dest_y =
                        landing_platform.bbox_top -
                        feet_offset - 1;

                    if (
                        dest_y < y &&
                        !place_meeting(
                            dest_x,
                            dest_y,
                            obj_Platform
                        ) &&
                        dist < best_distance
                    ) {

                        best_point = point;
                        best_distance = dist;
                        best_x = dest_x;
                        best_y = dest_y;
                    }
                }
            }
        }

        if (instance_exists(best_point)) {

            grapple_target = best_point;

            grapple_dest_x = best_x;
            grapple_dest_y = best_y;

            is_grappling = true;
            grapple_timer = grapple_max_time;

            grapple_cooldown =
                grapple_cooldown_max;

            retreat_jump_timer = 0;

            enemy_h_speed = 0;
            enemy_v_speed = 0;
        }
    }

    // ====================================
    // NORMAL RANGED MOVEMENT
    // ====================================

    if (!is_grappling) {

        if (retreat_jump_timer > 0) {

            enemy_h_speed =
                retreat_jump_direction *
                ranged_jump_speed;

            retreat_jump_timer--;

        } else if (!has_line_of_sight) {

            enemy_h_speed =
                facing_dir *
                ranged_reposition_speed;

            if (
                grounded &&
                special_cooldown <= 0
            ) {

                enemy_v_speed =
                    ranged_jump_force;

                special_cooldown = ceil(
                    game_get_speed(gamespeed_fps) * 1.5
                );
            }

        } else if (
            distance_to_player <
            ranged_retreat_trigger
        ) {

            enemy_h_speed =
                -facing_dir *
                ranged_retreat_speed;

            if (
                grounded &&
                special_cooldown <= 0
            ) {

                enemy_v_speed =
                    ranged_jump_force;

                retreat_jump_direction =
                    -facing_dir;

                retreat_jump_timer = ceil(
                    ranged_jump_distance /
                    max(0.1, ranged_jump_speed)
                );

                special_cooldown = ceil(
                    game_get_speed(gamespeed_fps) * 1.5
                );
            }

        } else if (
            distance_to_player >
            ranged_preferred_distance +
            ranged_distance_tolerance
        ) {

            enemy_h_speed =
                facing_dir * ranged_speed;

        } else if (
            distance_to_player <
            ranged_preferred_distance -
            ranged_distance_tolerance
        ) {

            enemy_h_speed =
                -facing_dir * ranged_speed;

        } else {

            enemy_h_speed = 0;
        }
    }
}

// ========================================
// GRAVITY AND COLLISIONS
// ========================================

if (!is_grappling) {
    enemy_gravity();
    enemy_movement();
}


// Melee shield trooper contact damage
if (object_index == obj_ShieldTrooper_Melee) {

    contact_damage_cooldown = max(0, contact_damage_cooldown - 1);

    var hit_player = instance_place(x, y, obj_Player);

    if (hit_player != noone
        && contact_damage_cooldown <= 0
        && hit_player.player_health > 0) {

        hit_player.player_health = max(
            0, hit_player.player_health - contact_damage
        );

        // 0.5-second damage cooldown
        contact_damage_cooldown = max(
            1, ceil(game_get_speed(gamespeed_fps) * 0.5)
        );
    }
}

// Animate after movement and collision resolution.
if (object_index == obj_ShieldTrooper_Melee) {
    var next_anim = spr_MeleeTrooper_Idle;
    var anim_fps = 5;
    if (!place_meeting(x, y + 1, obj_Platform)) {
        next_anim = spr_MeleeTrooper_Jump;
        anim_fps = 10;
    } else if (abs(x - anim_previous_x) > 0.01) {
        next_anim = shield_broken ? spr_MeleeTrooper_Run : spr_MeleeTrooper_Walk;
        anim_fps = shield_broken ? 16 : 8;
    }
    if (melee_anim_sprite != next_anim) {
        melee_anim_sprite = next_anim;
        melee_anim_frame = 0;
    } else {
        melee_anim_frame += anim_fps / max(1, game_get_speed(gamespeed_fps));
    }
    var frames = max(1, sprite_get_number(melee_anim_sprite));
    if (next_anim == spr_MeleeTrooper_Jump) {
        melee_anim_frame = min(melee_anim_frame, frames - 1);
    } else {
        melee_anim_frame = melee_anim_frame mod frames;
    }
}
