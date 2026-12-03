if (global.game_paused) exit;
if (!target_active) {
    respawn_timer--;
    if (respawn_timer <= 0) {
        x = spawn_x; y = spawn_y;
        target_health = target_max_health;
        patrol_direction = 1;
        target_active = true;
        visible = true;
    }
    exit;
}
if (patrol_range > 0) {
    x += patrol_speed * patrol_direction;
    if (x >= spawn_x + patrol_range) { x = spawn_x + patrol_range; patrol_direction = -1; }
    if (x <= spawn_x - patrol_range) { x = spawn_x - patrol_range; patrol_direction = 1; }
}
