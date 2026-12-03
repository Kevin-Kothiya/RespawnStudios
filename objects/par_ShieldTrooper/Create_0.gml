
/// par_ShieldTrooper - Create Event

// ========================================
// HEALTH AND DAMAGE
// ========================================

enemy_health = 100;

take_damage = function(_damage) {
    if (enemy_health <= 0) return;

    enemy_health -= _damage;
    enemy_health = max(0, enemy_health);
};

// ========================================
// BASIC MOVEMENT
// ========================================

enemy_move_speed = 0.6;
enemy_h_speed = 0;
enemy_v_speed = 0;
enemy_grav = 0.4;

facing_dir = 1;

shielded_speed = 0.6;
unshielded_speed = 2.8;
preferred_distance = 48;

// ========================================
// SHIELD
// ========================================

shield_broken = false;
shield_instance = noone;
shield_max_health = 60;
shield_break_initialized = false;

// ========================================
// COMBAT
// ========================================

attack_cooldown = 0;

// ========================================
// MELEE TROOPER SETTINGS
// ========================================

melee_speed = 3.2;
melee_jump_force = -10;
melee_jump_distance = 300;
melee_jump_speed = 8;

// Player distance required to initiate lunge
melee_lunge_min_range = 200;
melee_lunge_max_range = 300;

// Sprint-jump state
lunge_preparing = false;
lunge_windup = 0;
lunge_direction = 1;
lunge_timer = 0;

// ========================================
// RANGED TROOPER SETTINGS
// ========================================

ranged_speed = 2.6;
ranged_jump_force = -9;
ranged_jump_distance = 180;
ranged_jump_speed = 5;
ranged_retreat_speed = 5.0;

ranged_preferred_distance = 350;
ranged_distance_tolerance = 35;
ranged_retreat_trigger = 300;
ranged_reposition_speed = 2.4;

retreat_jump_timer = 0;
retreat_jump_direction = 1;

// ========================================
// SPECIAL MOVE COOLDOWN
// ========================================

special_cooldown = 0;
special_cooldown_max =
    game_get_speed(gamespeed_fps) * 2;

// ========================================
// RANGED GRAPPLE SETTINGS
// ========================================

grapple_enabled = true;
grapple_speed = 7;
grapple_max_range = 500;
grapple_min_height = 50;

grapple_target = noone;
is_grappling = false;

grapple_dest_x = x;
grapple_dest_y = y;

grapple_timer = 0;
grapple_max_time =
    game_get_speed(gamespeed_fps) * 3;

grapple_cooldown = 0;
grapple_cooldown_max =
    game_get_speed(gamespeed_fps) * 3;

// ========================================
// ADVANCED MELEE AI
// ========================================

// Platform jumping
melee_platform_jump_force = -11;
melee_platform_jump_speed = 4.5;
melee_platform_jump_range = 190;
melee_platform_jump_max_rise = 120;

melee_platform_jump_cooldown = 0;
melee_platform_jump_cooldown_max = 45;
melee_platform_jump_timer = 0;
melee_platform_jump_dir = 1;

// Dodging
melee_dodge_speed = 5.5;
melee_dodge_jump_force = -6;

// Percentage chance per eligible decision
melee_dodge_chance = 25;

melee_dodge_cooldown = 0;
melee_dodge_cooldown_max = 110;

melee_dodge_timer = 0;
melee_dodge_direction = 1;

// AI decision timing
melee_decision_timer = 30;
melee_decision_interval = 35;

// Lunge variations
melee_short_lunge = 120;
melee_medium_lunge = 220;
melee_long_lunge = 300;

melee_lunge_active_distance = melee_jump_distance;

// Longer lunges have longer preparation times
melee_lunge_windup_short = 12;
melee_lunge_windup_medium = 18;
melee_lunge_windup_long = 24;

// Melee contact damage (one hit per second per trooper).
contact_damage = 35;
contact_damage_cooldown = 0;

// Visual animation only; original sprite remains the collision mask.
melee_anim_sprite = spr_MeleeTrooper_Idle;
melee_anim_frame = 0;
melee_visual_height = 110;
melee_shield_visual_height = 90;

// Match the original rectangular mask to the new artwork dimensions.
melee_hitbox_width = 58;
melee_debug_hitbox = false;
if (object_index == obj_ShieldTrooper_Melee) {
    var old_bottom = bbox_bottom;
    mask_index = spr_ShieldTrooper;
    image_xscale = melee_hitbox_width / sprite_get_width(mask_index);
    image_yscale = melee_visual_height / sprite_get_height(mask_index);
    // Preserve the original foot position when enlarging the mask.
    y += old_bottom - bbox_bottom;
}
