
function player_melee() {
    if (variable_global_exists("game_paused") && global.game_paused) return;
    if (variable_global_exists("dialogue_active") && global.dialogue_active) return;

    melee_cooldown = max(0, melee_cooldown - 1);
    melee_attack_timer = max(0, melee_attack_timer - 1);

    // Start melee attack
    if (weapon_mode == 1 && melee_cooldown <= 0 &&
        (keyboard_check_pressed(ord("J")) ||
        mouse_check_button_pressed(mb_left))) {

        melee_cooldown = melee_cooldown_max;
        melee_attack_timer = melee_duration;
        melee_face = rifle_face;
        melee_hit_done = false;
    }

    // Apply damage during the attack
    if (melee_attack_timer > 0 &&
        !melee_hit_done &&
        melee_attack_timer <= melee_duration - 5) {

        melee_hit_done = true;

        var edge = melee_face > 0 ? bbox_right : bbox_left;

        var x1 = min(edge, edge + melee_face * melee_range);
        var x2 = max(edge, edge + melee_face * melee_range);
        var y1 = bbox_top + 6;
        var y2 = bbox_bottom - 6;

        // Check for regular enemies
        var target = collision_rectangle(
            x1, y1, x2, y2,
            par_Enemy, false, true
        );

        // Check for shield troopers
        if (target == noone) {
            target = collision_rectangle(
                x1, y1, x2, y2,
                par_ShieldTrooper, false, true
            );
        }

        // Apply damage
        if (target != noone) {

            if (variable_instance_exists(target, "shield_broken")) {

                var from_front =
                    (x - target.x) * target.facing_dir > 0;

                var has_shield =
                    !target.shield_broken &&
                    instance_exists(target.shield_instance);

                if (has_shield && from_front) {

                    // Damage the shield instead
                    var shield = target.shield_instance;

                    shield.shield_health = max(
                        0, shield.shield_health - melee_damage
                    );

                    if (shield.shield_health <= 0) {
                        target.shield_broken = true;
                        target.shield_instance = noone;

                        with (shield) {
                            instance_destroy();
                        }
                    }

                } else {
                    // Rear attack or broken shield
                    target.take_damage(melee_damage);
                }

            } else {
                // Regular enemy damage
                target.take_damage(melee_damage);
            }
        }
    }
}
