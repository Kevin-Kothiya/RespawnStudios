
/// Modular idle rifle rig.
// Visual feedback only; does not change collision or aim direction.
var hit_strength = rig_hit_timer / max(1, rig_hit_duration);
var hit_tint = merge_color(c_white, make_color_rgb(255, 65, 65), hit_strength);
var hit_alpha = 1 - 0.22 * hit_strength;
var hit_shift = dsin(rig_hit_timer * 75) * 2 * hit_strength;
var airborne_rifle = sprite_index == spr_Vector_Jump && !is_crouching;
if ((airborne_rifle || sprite_index == spr_Vector_Idle || sprite_index == spr_Vector_Walk || (is_crouching && sprite_index != spr_Vector_Jump)) && (rifle_idle || (airborne_rifle && weapon_mode == 1))) {

    // --------------------------------------------------
    // 1. BODY POSITION
    // --------------------------------------------------
    var sc = rifle_art_scale;
    var f = (weapon_mode == 1 && melee_attack_timer > 0) ? melee_face : rifle_face;
    var cx = (bbox_left + bbox_right) / 2 + hit_shift;
    var foot = bbox_bottom + 1;
    var waist_y = foot - (137 - (is_crouching ? rig_crouch_drop : 0)) * sc;
    var torso_y = waist_y - 126 * sc - rig_breath;

    // --------------------------------------------------
    // 2. HELMET POSITION
    // --------------------------------------------------
    var tilt = clamp(angle_difference(rifle_aim, f == 1 ? 0 : 180) * 0.30, -25, 25);

    var nx = cx + f * 4 * sc;
    var ny = torso_y + 15 * sc;

    var hx = nx - lengthdir_x(55 * sc, tilt - 90);
    var hy = ny - lengthdir_y(55 * sc, tilt - 90);

    // --------------------------------------------------
    // 3. RIFLE POSITION
    // --------------------------------------------------
    var a = rifle_aim;
    var sy = f * sc;
    var recoil = rifle_recoil * 0.35;

    var ax = cx + f * (25 - 70) * sc - lengthdir_x(recoil, a);
    var ay = torso_y + 51 * sc - lengthdir_y(recoil, a);

    var ox = ax - lengthdir_x(48 * sc, a) - lengthdir_x(34 * sy, a - 90);
    var oy = ay - lengthdir_y(48 * sc, a) - lengthdir_y(34 * sy, a - 90);

    // --------------------------------------------------
    // 4. SUPPORT ARM POSITION
    // --------------------------------------------------
    var grip_forward = 238;
    var grip_down = 55;

    var gx = ox + lengthdir_x(grip_forward * sc, a)
                + lengthdir_x(grip_down * sy, a - 90);

    var gy = oy + lengthdir_y(grip_forward * sc, a)
                + lengthdir_y(grip_down * sy, a - 90);

    var sx = cx + f * 25 * sc;
    var shy = torso_y + 51 * sc;

    var su = -74;
    var sv = 43;
    var sl = sqrt(su * su + sv * sv);

    var ux = su / sl;
    var uy = sv / sl;

    var dx = gx - sx;
    var dy = gy - shy;
    var dl = max(0.001, sqrt(dx * dx + dy * dy));

    var vx = -dy / dl * (-f) * sc;
    var vy = dx / dl * (-f) * sc;

    var mx = dx / sl * ux - vx * uy;
    var my = dy / sl * ux - vy * uy;

    var nx_arm = dx / sl * uy + vx * ux;
    var ny_arm = dy / sl * uy + vy * ux;

    var px = sx - 97 * mx - 25 * nx_arm;
    var py = shy - 97 * my - 25 * ny_arm;

    // --------------------------------------------------
    // 5. DRAWING ORDER (BACK TO FRONT)
    // --------------------------------------------------

    // Layer 1: Procedural lower body.
    if (rig_running || is_crouching || airborne_rifle) {

        // ----------------------------------------------
        // MOVEMENT SETTINGS
        // ----------------------------------------------

        var stride = lerp(55, 90, rig_gait_blend);
        var lift = lerp(20, 48, rig_gait_blend);

        // Shorter forward extension while walking.
        var stride_front = stride * lerp(0.70, 1.0, rig_gait_blend);
        var stride_back = stride;
		// Adjust stride when moving backwards.
		if (rig_gait_dir < 0) {

		    // Extend the leg further behind the character.
		    stride_front *= lerp(1.45, 1.55, rig_gait_blend);

		    // Reduce extension in front of the character.
		    stride_back *= lerp(1.0, 1.15, rig_gait_blend);
		}
		// Adjust stride when moving forwards.
		if (rig_gait_dir > 0) {
			stride_front *= lerp(1.00, 0.85, rig_gait_blend);
			stride_back *= lerp(1.00, 1.35, rig_gait_blend);
		}

        // Crouch steps are short and low; standing gait remains unchanged.
        if (is_crouching) {
            stride_front = 19;
            stride_back = 24;
            lift = 9;
        }
        // Hip positioning.
        var hip_top = waist_y - 25 * sc - rig_breath;

        // ----------------------------------------------
        // LIMB DRAWING FUNCTION
        // ----------------------------------------------

        // Map two artwork anchors to two world points.
        var limb = function(
            _spr, _ax, _ay, _bx, _by,
            _x1, _y1, _x2, _y2,
            _face, _thick, _alpha
        ) {
            var _u = _bx - _ax;
            var _v = _by - _ay;
            var _l = sqrt(_u * _u + _v * _v);

            var _dx = _x2 - _x1;
            var _dy = _y2 - _y1;

            var _d = max(
                0.001,
                sqrt(_dx * _dx + _dy * _dy)
            );

            var _vx = -_dy / _d * _face * _thick;
            var _vy = _dx / _d * _face * _thick;

            var _mx = _dx * _u / (_l * _l) - _vx * _v / _l;
            var _my = _dy * _u / (_l * _l) - _vy * _v / _l;

            var _nx = _dx * _v / (_l * _l) + _vx * _u / _l;
            var _ny = _dy * _v / (_l * _l) + _vy * _u / _l;

            var _px = _x1 - _ax * _mx - _ay * _nx;
            var _py = _y1 - _ax * _my - _ay * _ny;

            var _w = sprite_get_width(_spr);
            var _h = sprite_get_height(_spr);

            draw_sprite_pos(
                _spr, 0,
                _px, _py,
                _px + _w * _mx,
                _py + _w * _my,
                _px + _w * _mx + _h * _nx,
                _py + _w * _my + _h * _ny,
                _px + _h * _nx,
                _py + _h * _ny,
                _alpha
            );
        };

        // ----------------------------------------------
        // PROCEDURAL LEG ANIMATION
        // ----------------------------------------------

        // Far leg first, then pelvis, then near leg.
        for (var i = 0; i < 2; i++) {

            var near = i == 1;

            // Legs alternate by 180 degrees.
            var phase = ((rig_run_phase + i * 180) mod 360) / 360;

            // Hip joint positions.
            var hipx = cx + f * (near ? -12 : 17) * sc;
            var hipy = hip_top + 35 * sc;

            // Ground contact duration.
            var stance = is_crouching ? 0.72 : lerp(0.62, 0.42, rig_gait_blend);

            var step_x, step_lift, boot_angle;

            // ------------------------------------------
            // FOOT ROTATION SETTINGS
            // ------------------------------------------

            var heel_angle = lerp(15, 25, rig_gait_blend);
            var toe_angle = lerp(25, 45, rig_gait_blend);
            var swing_angle = lerp(15, 30, rig_gait_blend);

            // ------------------------------------------
            // STANCE PHASE
            // ------------------------------------------

            if (phase < stance) {

                var t = phase / stance;

                // Asymmetric stride prevents excessive
                // forward extension during walking.
                step_x = lerp(
                    stride_front,
                    -stride_back,
                    t
                );

                step_lift = 0;

                if (t < 0.25) {

                    // Heel strike: toes raised.
                    boot_angle = lerp(
                        heel_angle,
                        0,
                        t / 0.25
                    );

                } else if (t < 0.65) {

                    // Foot planted flat.
                    boot_angle = 0;

                } else {

                    // Push-off: heel rises.
                    boot_angle = lerp(
                        0,
                        -toe_angle,
                        (t - 0.65) / 0.35
                    );
                }

            // ------------------------------------------
            // SWING PHASE
            // ------------------------------------------

            } else {

                var t = (phase - stance) / (1 - stance);
                var eased = t * t * (3 - 2 * t);

                // Return the foot forward without
                // extending it too far ahead.
                step_x = lerp(
                    -stride_back,
                    stride_front,
                    eased
                );

                // Refined walking foot trajectory.
                // Preserve the original sprint trajectory.
                var lift_power = lerp(1.5, 1.0, rig_gait_blend);

                var lift_curve = power(
                    max(0, dsin(t * 180)),
                    lift_power
                );

                step_lift = lift_curve * lift;

                if (t < 0.5) {

                    // Foot lifts behind the character.
                    boot_angle = lerp(
                        -toe_angle,
                        -swing_angle,
                        t * 2
                    );

                } else {

                    // Prepare for the next heel strike.
                    boot_angle = lerp(
                        -swing_angle,
                        heel_angle,
                        (t - 0.5) * 2
                    );
                }
            }

            if (is_crouching && !rig_running) {
                step_x = near ? -17 : 24;
                step_lift = 0;
                boot_angle = 0;
            } else if (is_crouching) {
                boot_angle *= 0.4;
            }

            // Airborne pose: tuck on ascent, extend on descent.
            if (airborne_rifle) {
                var tuck = 1 - clamp((v_speed + 2) / 10, 0, 1);
                step_x = near ? lerp(12, 35, tuck) : lerp(-14, -30, tuck);
                step_lift = near ? lerp(4, 42, tuck) : lerp(8, 29, tuck);
                boot_angle = near ? lerp(-8, 12, tuck) : lerp(-12, -28, tuck);
            }

            // ------------------------------------------
            // ANKLE POSITION
            // ------------------------------------------

            var ankle_x = hipx
                + f * ((airborne_rifle || (is_crouching && !rig_running)) ? 1 : rig_gait_dir) * step_x * sc;

            var ankle_y = foot
                - (19 + step_lift) * sc;

            // ------------------------------------------
            // TWO-BONE INVERSE KINEMATICS
            // ------------------------------------------

            // Original leg lengths preserved.
            var l1 = lerp(56, 59, rig_gait_blend) * sc;
            var l2 = lerp(61, 65, rig_gait_blend) * sc;

            var ddx = ankle_x - hipx;
            var ddy = ankle_y - hipy;

            var dist = max(
                0.01,
                sqrt(ddx * ddx + ddy * ddy)
            );

            var reach = clamp(
                dist,
                abs(l1 - l2) + 0.01,
                l1 + l2 - 0.01
            );

            var ux_leg = ddx / dist;
            var uy_leg = ddy / dist;

            ankle_x = hipx + ux_leg * reach;
            ankle_y = hipy + uy_leg * reach;

            var along = (
                l1 * l1 - l2 * l2 + reach * reach
            ) / (2 * reach);

            var bend = sqrt(
                max(0, l1 * l1 - along * along)
            );

            // Knee bends toward the character's front.
            var kx = hipx + ux_leg * along
                + f * uy_leg * bend;

            var ky = hipy + uy_leg * along
                - f * ux_leg * bend;

            var thigh_thick = sc * 0.28;
			var calf_thick = sc * 0.24;

            // ------------------------------------------
            // DRAW HIP, THIGH AND CALF
            // ------------------------------------------

			if (near) {

			    // Draw pelvis.
			    draw_sprite_ext(
			        spr_Player_Hips, 0,
			        cx - f * 64 * sc,
			        hip_top,
			        f * sc * 0.70,
			        sc * 0.48,
			        0, hit_tint, hit_alpha
			    );

			    // Near upper leg.
			    limb(
			        spr_Player_Thigh_Near,
			        107, 45,
			        107, 305,
			        hipx, hipy,
			        kx, ky,
			        -f, thigh_thick, hit_alpha
			    );

			    // Near lower leg.
			    limb(
			        spr_Player_Calf_Near,
			        180, 45, 105, 280,
			        kx, ky,
			        ankle_x, ankle_y,
			        -f, calf_thick, hit_alpha
			    );

			} else {

			    // Far upper leg.
			    limb(
			        spr_Player_Thigh_Far,
			        104, 45,
			        104, 305,
			        hipx, hipy,
			        kx, ky,
			        -f, thigh_thick, hit_alpha
			    );

			    // Far lower leg.
			    limb(
			        spr_Player_Calf_Far,
			        140, 40, 140, 275,
			        kx, ky,
			        ankle_x, ankle_y,
			        -f, calf_thick, hit_alpha
			    );
			}

            // ------------------------------------------
            // DRAW FOOT WITH ANKLE ROTATION
            // ------------------------------------------

            var boot = near
                ? spr_Player_Foot_Near
                : spr_Player_Foot_Far;

            var boot_scale = sc * 0.26;
            var ba = boot_angle * f * (airborne_rifle ? 1 : rig_gait_dir);

            // Compensate for rotation around the ankle.
            var bx = ankle_x
                - lengthdir_x(f * 100 * boot_scale, ba)
                - lengthdir_x(125 * boot_scale, ba - 90);

            var by = ankle_y
                - lengthdir_y(f * 100 * boot_scale, ba)
                - lengthdir_y(125 * boot_scale, ba - 90);

            draw_sprite_ext(
                boot, 0,
                bx, by,
                f * boot_scale,
                boot_scale,
                ba, hit_tint, hit_alpha
            );
        }

    } else {

        // Original idle lower body.
        draw_sprite_ext(
            spr_Player_Legs_Idle, 0,
            cx - f * 93 * sc,
            foot - 147 * sc,
            f * sc, sc,
            0, hit_tint, hit_alpha
        );
    }

    // --------------------------------------------------
    // LAYER 2: SUPPORT ARM (BEHIND TORSO)
    // --------------------------------------------------

    if (weapon_mode == 0) {
    draw_sprite_pos(
        spr_Player_Support_Arm, 0,
        px, py,
        px + 127 * mx,
        py + 127 * my,
        px + 127 * mx + 91 * nx_arm,
        py + 127 * my + 91 * ny_arm,
        px + 91 * nx_arm,
        py + 91 * ny_arm,
        hit_alpha
    );
    } else {
        draw_sprite_ext(spr_Player_Support_Arm,0,cx-f*30*sc,torso_y+40*sc,f*sc,sc,-f*20,hit_tint,hit_alpha);
    }

    // --------------------------------------------------
    // LAYER 3: TORSO
    // --------------------------------------------------

    draw_sprite_ext(
        spr_Player_Torso, 0,
        cx - f * 70 * sc,
        torso_y,
        f * sc, sc,
        0, hit_tint, hit_alpha
    );

    // --------------------------------------------------
    // LAYER 4: HELMET
    // --------------------------------------------------

    draw_sprite_ext(
        spr_Player_Head, 0,
        hx, hy,
        f * sc, sc,
        tilt, hit_tint, hit_alpha
    );

    // --------------------------------------------------
    // LAYER 5: MAIN ARM AND RIFLE
    // --------------------------------------------------

    if (weapon_mode == 0) {
    draw_sprite_ext(
        spr_Player_Rifle_Arm, 0,
        ox, oy,
        sc, sy,
        a, hit_tint, hit_alpha
    );
    } else {
        var swing = -25;
        if (melee_attack_timer > 0) {
            var progress = 1 - melee_attack_timer / melee_duration;
            if (progress < 0.25) swing = lerp(-25, 85, progress / 0.25);
            else if (progress < 0.70) swing = lerp(85, -65, (progress - 0.25) / 0.45);
            else swing = lerp(-65, -25, (progress - 0.70) / 0.30);
        }
        var blade_angle = (f == 1 ? 0 : 180) + f * swing;
        var blade_x = ax - lengthdir_x(48*sc, blade_angle) - lengthdir_x(34*sy, blade_angle-90);
        var blade_y = ay - lengthdir_y(48*sc, blade_angle) - lengthdir_y(34*sy, blade_angle-90);
        draw_sprite_ext(spr_Player_Blade_Arm,0,blade_x,blade_y,sc,sy,blade_angle,hit_tint,hit_alpha);

        // Energy slash animation
        if (weapon_mode == 1 && melee_attack_timer > 0) {

            var swipe_progress = clamp(
                (melee_duration - melee_attack_timer)
                / max(1, melee_duration - 1),
                0, 1
            );

            // Animation frame
            var swipe_last = sprite_get_number(spr_Player_MeleeSwipe) - 1;

            var swipe_frame = clamp(round(lerp(
                melee_swipe_start_frame,
                melee_swipe_end_frame,
                swipe_progress
            )), 0, swipe_last);

            // Swipe rotation
            var swipe_rotation = melee_swipe_rotation + lerp(
                melee_swipe_start_angle,
                melee_swipe_end_angle,
                swipe_progress
            );

            if (melee_swipe_follow_blade) {
                swipe_rotation += swing;
            }

            // Use the exact anchor of the blade arm, not the player hitbox.
            var pivot_x = ax + f * melee_swipe_offset_x;
            var pivot_y = ay + melee_swipe_offset_y;

            // Orbit follows the blade angle, independent of artwork rotation.
            var orbit_angle = swing;
            var rot_x = lengthdir_x(melee_swipe_origin_x, orbit_angle)
                      + lengthdir_x(melee_swipe_origin_y, orbit_angle - 90);
            var rot_y = lengthdir_y(melee_swipe_origin_x, orbit_angle)
                      + lengthdir_y(melee_swipe_origin_y, orbit_angle - 90);
            var swipe_x = pivot_x + f * rot_x;
            var swipe_y = pivot_y + rot_y;

            // Draw the swipe
            draw_sprite_ext(
        	    spr_Player_MeleeSwipe,
        	    swipe_frame,
        	    swipe_x,
        	    swipe_y,
        	    melee_face * melee_swipe_scale * melee_swipe_flip_x,
        	    melee_swipe_scale * melee_swipe_flip_y,
        	    swipe_rotation * melee_face,
        	    c_white,
        	    1
        	);
        }
    }

} else {

    draw_sprite_ext(sprite_index, image_index, x + hit_shift, y, image_xscale, image_yscale, image_angle, hit_tint, image_alpha * hit_alpha);
}



// ------------------------------------------------------
// DEBUG COLLISION BOX
// ------------------------------------------------------

//draw_set_color(c_lime);
//draw_rectangle(
//    bbox_left,
//    bbox_top,
//    bbox_right,
//    bbox_bottom,
//    true
//);
//draw_set_color(c_white);
