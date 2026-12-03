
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
    instance_create_layer(x, y, layer, obj_Grenade_Explosion);
	play_sfx(snd_explosion, 10, false);

    // ----- EXPLOSION DAMAGE -----
    // Copy the settings into local variables: the grenade's own variables
    // can't be read inside the 'with' blocks below.
    var _gx  = x;
    var _gy  = y;
    var _rad = blast_radius;
    var _max = blast_damage_max;
    var _min = blast_damage_min;

    with (obj_BreakableCrate) {
        var _dist = point_distance(_gx, _gy, clamp(_gx,bbox_left,bbox_right), clamp(_gy,bbox_top,bbox_bottom));
        if (_dist <= _rad) take_damage(ceil(lerp(_max,_min,_dist/_rad)));
    }
    with (obj_TrainingTarget) {
        if (target_active) {
            var _dist = point_distance(_gx, _gy, clamp(_gx,bbox_left,bbox_right), clamp(_gy,bbox_top,bbox_bottom));
            if (_dist <= _rad) take_damage(ceil(lerp(_max,_min,_dist/_rad)));
        }
    }
    // Hurt the player if they are inside the blast
    with (obj_Player) {
        // Closest point on the player's collision box to the grenade
        var _px   = clamp(_gx, bbox_left, bbox_right);
        var _py   = clamp(_gy, bbox_top,  bbox_bottom);
        var _dist = point_distance(_gx, _gy, _px, _py);

        if (_dist <= _rad) {
            // Full damage at the centre, less toward the edge
            var _dmg = ceil(lerp(_max, _min, _dist / _rad));
            player_health = max(0, player_health - _dmg);
        }
    }

    // Hurt every enemy inside the blast (par_Enemy covers all enemy types)
    with (par_Enemy) {
        var _ex    = clamp(_gx, bbox_left, bbox_right);
        var _ey    = clamp(_gy, bbox_top,  bbox_bottom);
        var _edist = point_distance(_gx, _gy, _ex, _ey);

        if (_edist <= _rad) {
            take_damage(ceil(lerp(_max, _min, _edist / _rad)));
        }
    }

    // Shield troopers use a separate parent in AL's project.
    with (par_ShieldTrooper) {
        var _sx = clamp(_gx, bbox_left, bbox_right);
        var _sy = clamp(_gy, bbox_top, bbox_bottom);
        var _sdist = point_distance(_gx, _gy, _sx, _sy);
        if (_sdist <= _rad) {
            take_damage(ceil(lerp(_max, _min, _sdist / _rad)));
        }
    }
	
	    // Hurt the turret if it is inside the blast
    with (obj_Turret_Gun_2) {
        var _tx    = clamp(_gx, bbox_left, bbox_right);
        var _ty    = clamp(_gy, bbox_top,  bbox_bottom);
        var _tdist = point_distance(_gx, _gy, _tx, _ty);
        if (_tdist <= _rad) {
            take_damage(ceil(lerp(_max, _min, _tdist / _rad)));
        }
    }

    instance_destroy();
}