
/// obj_TrooperShield - End Step Event

if (global.game_paused) exit;

// Destroy the shield if its owner is gone
if (!instance_exists(owner)) {
    instance_destroy();
    exit;
}

// Follow the trooper
x = owner.x + owner.facing_dir * shield_offset_x;
y = owner.y + shield_offset_y;

// Face the same direction as the trooper
image_xscale = owner.facing_dir;
