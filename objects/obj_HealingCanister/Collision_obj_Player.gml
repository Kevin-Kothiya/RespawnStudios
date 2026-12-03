if (global.game_paused) exit;
if (other.player_health >= 100) exit;
other.player_health = min(100, other.player_health + 50);
instance_destroy();
