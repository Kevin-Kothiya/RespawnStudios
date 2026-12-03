/// @description Enemy Properties

enemy_health = 100;
enemy_damage = 10;

// Speed settings
enemy_move_speed = 1;        // Horizontal movement speed
enemy_jump_force = -12;       // Jump power (negative moves upwards)
enemy_grav = 0.4;            // Gravity applied per frame

// Velocity trackers
enemy_h_speed = 0;           // Current horizontal velocity
enemy_v_speed = 0;           // Current vertical velocity

// Shared AI state (required by Pierre's ranged/jumping enemy AI)
enemy_jump_cooldown = 0;
enemy_air_dir = 1;
sight_range = 900;
keep_distance = 450;
fire_rate = 75;
fire_timer = 0;
bullet_speed = 8;
enemy_patrol_dir = 1;
enemy_commit_dir = 0;
enemy_commit_timer = 0;


// ========================================
// CENTRALIZED ENEMY DAMAGE AND DEATH
// ========================================

// Prevent an enemy from dying more than once
enemy_dead = false;

// Store maximum health for future health bars
enemy_max_health = enemy_health;


// FUNCTION: Take damage from any weapon
take_damage = function(_amount)
{
    // Ignore damage if already defeated
    if (enemy_dead)
    {
        return;
    }

    // Prevent negative damage or healing by accident
    var damage = max(0, _amount);

    if (damage <= 0)
    {
        return;
    }

    // Reduce this enemy's health
    enemy_health = max(0, enemy_health - damage);

    show_debug_message(
        "Enemy " + string(id)
        + " took " + string(damage)
        + " damage. HP: " + string(enemy_health)
    );

    // Check for death
    if (enemy_health <= 0)
    {
        die();
    }
};


// FUNCTION: Enemy death
die = function()
{
    // Prevent duplicate death processing
    if (enemy_dead)
    {
        return;
    }

    enemy_dead = true;

    show_debug_message(
        "Enemy " + string(id) + " defeated!"
    );

    // FUTURE FEATURES:
    // Play death animation
    // Drop weapon or ammunition
    // Award experience or currency

    // Remove the enemy
    instance_destroy();
};


// ========================================
// MODULAR ENEMY ANIMATION SETTINGS
// ========================================

// Enable individually in ranged child objects
enemy_rig_enabled = false;

// Sprite resources
enemy_spr_idle = spr_HeavyEnemy_Body_Idle;
enemy_spr_run = spr_HeavyEnemy_Body_Run;
enemy_spr_head = spr_HeavyEnemy_Head;
enemy_spr_arm = spr_HeavyEnemy_Rifle_Arm;

// Sprite scaling
enemy_rig_scale = 0.5;
enemy_head_scale = 1;
enemy_arm_scale = 1;

// Facing direction
enemy_face = 1;

// Aiming settings
enemy_has_target = false;
enemy_aim_dir = 0;
enemy_aim_tolerance = 5;
enemy_aim = 0;
enemy_aim_target = 0;
enemy_aim_speed = 0.25;
enemy_aim_max_angle = 80;

// Head rotation settings
enemy_head_angle = 0;
enemy_head_aim_multiplier = 0.4;
enemy_head_max_angle = 30;

// Body positioning
enemy_body_offset_x = 0;
enemy_body_offset_y = 0;

// Neck position relative to feet
enemy_neck_offset_x = -5;
enemy_neck_offset_y = -50;

// Shoulder position relative to feet
enemy_shoulder_offset_x = -5;
enemy_shoulder_offset_y = -48;

// Rifle muzzle relative to shoulder
enemy_muzzle_offset_x = 55;
enemy_muzzle_offset_y = 5;

// Recoil
enemy_recoil = 0;
enemy_recoil_strength = 4;
enemy_recoil_recovery = 0.25;

// Running animation
enemy_run_frame = 0;
enemy_run_fps = 16;
enemy_is_moving = false;

// Track actual movement
enemy_previous_x = x;

// Debugging
enemy_rig_debug = false;




// ========================================
// HEAVY ENEMY MODULAR SPRITES
// ========================================

if (object_index == obj_EnemyHeavy)
{
    enemy_rig_enabled = true;

    // Heavy enemy artwork
    enemy_spr_idle = asset_get_index("spr_HeavyEnemy_Body_Idle");
    enemy_spr_run  = asset_get_index("spr_HeavyEnemy_Body_Run");
    enemy_spr_head = asset_get_index("spr_HeavyEnemy_Head");
    enemy_spr_arm  = asset_get_index("spr_HeavyEnemy_Rifle_Arm");

    // Sprite scales
    enemy_rig_scale = 0.60;
    enemy_head_scale = 1.5;
    enemy_arm_scale = 1.5;

    // Body position
    enemy_body_offset_x = 0;
    enemy_body_offset_y = 0;

    // Head attachment
    enemy_neck_offset_x = -3;
    enemy_neck_offset_y = -70;

    // Rifle attachment
    enemy_shoulder_offset_x = -8;
    enemy_shoulder_offset_y = -52;

    // Muzzle position relative to shoulder
    enemy_muzzle_offset_x = 65;
    enemy_muzzle_offset_y = 8;

    // Rotation
    enemy_aim_speed = 0.25;
    enemy_aim_max_angle = 85;

    enemy_head_aim_multiplier = 0.50;
    enemy_head_max_angle = 40;

    // Animation
    enemy_run_fps = 12;

    // Recoil
    enemy_recoil_strength = 5;
    enemy_recoil_recovery = 0.25;

    // Show attachment points
    enemy_rig_debug = false;
}

// Disable modular drawing if any sprites are missing
if (enemy_rig_enabled)
{
    enemy_rig_enabled =
        sprite_exists(enemy_spr_idle) &&
        sprite_exists(enemy_spr_run) &&
        sprite_exists(enemy_spr_head) &&
        sprite_exists(enemy_spr_arm);
}

// Base rifle infantry (both existing base object variants inherit this event).
if (object_index == obj_Enemy || object_index == obj_Enemy_1)
{
    enemy_rig_enabled = true;
    enemy_spr_idle = spr_Enemy_Idle_Anim;
    enemy_spr_run = spr_Enemy_Run;
    enemy_spr_head = spr_Enemy_Head;
    enemy_spr_arm = spr_Enemy_RifleArm;
    enemy_move_speed = 2.8;
    enemy_body_height = 91;
    enemy_idle_scale = enemy_body_height / sprite_get_height(enemy_spr_idle);
    enemy_run_scale = enemy_body_height / sprite_get_height(enemy_spr_run);
    enemy_rig_scale = enemy_idle_scale;
    enemy_head_scale = 1.3;
    enemy_arm_scale = 1.3;
    // Initial pivots measured from the right-facing idle artwork.
    enemy_neck_offset_x = 0;
    enemy_neck_offset_y = -60;
    enemy_shoulder_offset_x = -8;
    enemy_shoulder_offset_y = -55;
    enemy_muzzle_offset_x = 720 * enemy_rig_scale;
    enemy_muzzle_offset_y = 25 * enemy_rig_scale;
    enemy_run_fps = 8;
    enemy_aim_speed = 0.35;
    enemy_aim_max_angle = 85;
    enemy_head_max_angle = 30;
    enemy_recoil_strength = 3;
    fire_rate = 50;
    keep_distance = 320;
    sight_range = 750;
    enemy_rig_debug = false;
}
