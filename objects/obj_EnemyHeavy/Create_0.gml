
/// obj_EnemyHeavy - Create Event

// Initialize all shared enemy variables and functions
event_inherited();

// Heavy enemy properties
enemy_health = 200;
enemy_max_health = enemy_health;

enemy_damage = 20;
enemy_move_speed = 1.6;

// Make this enemy physically larger
image_xscale = 0.65;
image_yscale = 0.65;

// Shooting alignment
enemy_aim_tolerance = 5;
enemy_has_target = false;
enemy_aim_dir = 0;

// Verify that all modular sprites exist
if (enemy_rig_enabled)
{
    enemy_rig_enabled =
        sprite_exists(enemy_spr_idle) &&
        sprite_exists(enemy_spr_run) &&
        sprite_exists(enemy_spr_head) &&
        sprite_exists(enemy_spr_arm);
}
// Independent body scales; head and arm use the idle artwork scale.
enemy_body_height = 100;
enemy_idle_scale = enemy_body_height / sprite_get_height(enemy_spr_idle);
enemy_run_scale = enemy_body_height / sprite_get_height(enemy_spr_run);
enemy_rig_scale = enemy_idle_scale;
enemy_head_scale = 1.0;
enemy_arm_scale = 1.0;
enemy_neck_offset_x = 0;
enemy_neck_offset_y = -70;
enemy_shoulder_offset_x = -8;
enemy_shoulder_offset_y = -60;
enemy_muzzle_offset_x = 740 * enemy_rig_scale;
enemy_muzzle_offset_y = 65 * enemy_rig_scale;
enemy_rig_debug = false;
