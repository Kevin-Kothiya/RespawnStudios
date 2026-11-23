
if (global.game_paused)
{
    exit;
}

// Gravity
v_speed += grav;

// HORIZONTAL COLLISION (bounce off walls)
if (place_meeting(x + h_speed, y, obj_Platform)) {
    var _dir   = sign(h_speed);
    var _tries = ceil(abs(h_speed)) + 1;
    while (_tries > 0 && _dir != 0 && !place_meeting(x + _dir, y, obj_Platform)) {
        x += _dir;
        _tries--;
    }
    h_speed *= -bounce_damp;
}
x += h_speed;

// VERTICAL COLLISION (bounce off floors and ceilings)
if (place_meeting(x, y + v_speed, obj_Platform)) {
    var _dir   = sign(v_speed);
    var _tries = ceil(abs(v_speed)) + 1;
    while (_tries > 0 && _dir != 0 && !place_meeting(x, y + _dir, obj_Platform)) {
        y += _dir;
        _tries--;
    }
    v_speed *= -bounce_damp;
    h_speed *= 0.8;                       // ground friction
    if (abs(v_speed) < 1) v_speed = 0;    // stop tiny bounces
}
y += v_speed;

if (abs(h_speed) < 0.1) h_speed = 0;

// Spin while moving
image_angle -= h_speed * 2;

// Fuse
fuse -= 1;
if (fuse <= 0) {
    // Spawn the explosion animation where the grenade is
    instance_create_layer(x, y, "Visible_Instances", obj_Grenade_Explosion);

    // TODO: damage nearby enemies here

    instance_destroy();
}