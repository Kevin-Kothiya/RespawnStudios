crate_health = 30;
take_damage = function(_damage) {
    crate_health -= _damage;
    if (crate_health <= 0) instance_destroy();
};
