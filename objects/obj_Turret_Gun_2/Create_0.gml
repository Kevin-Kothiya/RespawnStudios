base = noone;   // found automatically in the Step event

// Where the pivot sits relative to the base's top-left corner (tune these)
pivot_off_x = 76;
pivot_off_y = 15;

aim_dir      = 0;
turn_speed   = 4;
sight_range  = 1100;
muzzle_dist  = 83;
fire_rate    = 60;
fire_timer   = 0;
bullet_speed = 8;

can_see = false;
px = x;
py = y;
use_line_of_sight = true;   // set to false to test whether walls are the problem

in_range = false;
blocker  = noone;

// ----- Health -----
turret_max_health = 500;
turret_health     = turret_max_health;
turret_dead       = false;

// Called by bullets, grenades and melee (same name the enemies use)
take_damage = function(_amount)
{
    if (turret_dead) return;

    var _dmg = max(0, _amount);
    if (_dmg <= 0) return;

    turret_health = max(0, turret_health - _dmg);

    if (turret_health <= 0) turret_die();
};

// Explode, then remove both the gun and the base
turret_die = function()
{
    turret_dead = true;

    var _base = instance_exists(base) ? base : instance_nearest(x, y, obj_Turret_Base_2);

    // Explosion in the middle of the base (same pivot maths as turret_shoot)
    var _ex = x;
    var _ey = y;
    if (_base != noone)
    {
        var _a = _base.image_angle;
        _ex = _base.x + lengthdir_x(76 * _base.image_xscale, _a)
                      + lengthdir_x(35 * _base.image_yscale, _a - 90);
        _ey = _base.y + lengthdir_y(76 * _base.image_xscale, _a)
                      + lengthdir_y(35 * _base.image_yscale, _a - 90);
    }

    instance_create_depth(_ex, _ey, depth - 10, obj_Turret_Explosion);
    audio_play_sound(snd_explosion, 10, false);

    if (_base != noone) with (_base) instance_destroy();
    instance_destroy();
};