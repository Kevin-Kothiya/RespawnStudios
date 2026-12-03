if (global.game_paused) exit;
if (instance_exists(obj_Player)) {
 var p = instance_nearest(x,y,obj_Player);
 if (point_distance(x,y,clamp(x,p.bbox_left,p.bbox_right),clamp(y,p.bbox_top,p.bbox_bottom)) <= trigger_radius) triggered = true;
}
if (triggered) {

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