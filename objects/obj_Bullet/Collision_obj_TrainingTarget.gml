if (global.game_paused || !other.target_active) exit;
var _damage = bullet_damage;
with (other) take_damage(_damage);
instance_destroy();
