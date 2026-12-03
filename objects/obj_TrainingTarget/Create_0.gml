target_max_health = 20;
target_health = target_max_health;
respawn_seconds = 3;
respawn_timer = 0;
target_active = true;
patrol_range = 0;
patrol_speed = 2;
patrol_direction = 1;
spawn_x = x;
spawn_y = y;
take_damage = function(_damage) {
    if (!target_active) return;
    target_health -= _damage;
    if (target_health <= 0) {
        target_active = false;
        visible = false;
        respawn_timer = max(1, round(respawn_seconds * game_get_speed(gamespeed_fps)));
    }
};
