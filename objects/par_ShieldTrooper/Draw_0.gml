
/// par_ShieldTrooper - Draw Event

if (object_index == obj_ShieldTrooper_Melee) {
    var art = melee_anim_sprite;
    var sc = melee_visual_height / sprite_get_height(art);
	// Jump animation size correction
	if (art == spr_MeleeTrooper_Jump) {
	    sc *= 1.25;
	}
    var cx = (bbox_left + bbox_right) * 0.5;
    var feet = bbox_bottom + 1;
    var ox = cx + facing_dir * (sprite_get_xoffset(art) - sprite_get_width(art) * 0.5) * sc;
    var oy = feet + (sprite_get_yoffset(art) - sprite_get_height(art)) * sc;
    draw_sprite_ext(art, floor(melee_anim_frame), ox, oy,
        facing_dir * sc, sc, 0, image_blend, image_alpha);
} else {
    draw_self();
}

//draw_set_color(c_white);
//draw_set_halign(fa_center);

//draw_text(
//    x,
//    bbox_top - 24,
//    "HP: " + string(enemy_health)
//);

//draw_set_halign(fa_left);


// ========================================
// GRAPPLE CABLE
// ========================================

if (
    object_index == obj_ShieldTrooper_Ranged &&
    is_grappling &&
    instance_exists(grapple_target)
) {

    draw_set_color(c_aqua);

    draw_line_width(
        x,
        y,
        grapple_target.x,
        grapple_target.y,
        2
    );

    draw_set_color(c_white);
}

if (object_index == obj_ShieldTrooper_Melee && melee_debug_hitbox) {
    draw_set_color(c_lime);
    draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, true);
    draw_set_color(c_white);
}
