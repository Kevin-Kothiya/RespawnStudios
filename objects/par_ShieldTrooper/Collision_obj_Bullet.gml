
/// par_ShieldTrooper - Collision with obj_Bullet

if (global.game_paused) exit;

// Save the bullet's information before destroying it
var damage = other.bullet_damage;
var bullet_x = other.x;
var bullet_y = other.y;

// Determine whether the shot is coming from the front
var from_front = (bullet_x - x) * facing_dir > 0;

// Shots sufficiently high on the body bypass the shield
var body_height = bbox_bottom - bbox_top;
var from_above = bullet_y < bbox_top + body_height * 0.30;

// Check whether an intact shield is attached
var has_shield = !shield_broken
    && instance_exists(shield_instance);

if (has_shield && from_front && !from_above) {

    // Frontal shots damage the shield instead
    var shield = shield_instance;

    shield.shield_health -= damage;

    if (shield.shield_health <= 0) {
        shield.shield_health = 0;

        shield_broken = true;
        shield_instance = noone;

        with (shield) {
            instance_destroy();
        }
    }

} else {

    // Rear, high, and unshielded shots damage the body
    take_damage(damage);
}

// Remove the bullet
with (other) {
    instance_destroy();
}
