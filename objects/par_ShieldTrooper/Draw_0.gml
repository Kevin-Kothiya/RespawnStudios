
/// par_ShieldTrooper - Draw Event

draw_self();

draw_set_color(c_white);
draw_set_halign(fa_center);

draw_text(
    x,
    bbox_top - 24,
    "HP: " + string(enemy_health)
);

draw_set_halign(fa_left);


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
