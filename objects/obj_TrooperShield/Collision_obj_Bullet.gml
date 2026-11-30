
/// obj_TrooperShield - Collision with obj_Bullet

if (global.game_paused) exit;

// Only process hits while the shield exists
if (shield_health <= 0) exit;

// Read damage from the bullet that hit the shield
var damage = other.bullet_damage;

// Damage the shield
shield_health -= damage;

// Destroy the bullet
with (other) {
    instance_destroy();
}

// Break the shield
if (shield_health <= 0) {
    shield_health = 0;

    if (instance_exists(owner)) {
        owner.shield_broken = true;
        owner.shield_instance = noone;
    }

    instance_destroy();
}
