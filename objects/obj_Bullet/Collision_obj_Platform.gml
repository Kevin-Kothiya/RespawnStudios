if (global.game_paused) exit;
if (other.object_index == obj_BreakableCrate) {
    var _damage = bullet_damage;
    with (other) take_damage(_damage);
}
instance_destroy();
