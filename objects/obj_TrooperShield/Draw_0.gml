
/// obj_TrooperShield - Draw Event

if (instance_exists(owner) && owner.object_index == obj_ShieldTrooper_Melee) {
    var art = spr_MeleeTrooper_Shield;
    var sc = owner.melee_shield_visual_height / sprite_get_height(art);
    var f = owner.facing_dir;
    var ox = x + f * (sprite_get_xoffset(art) - sprite_get_width(art) * 0.5) * sc;
    var oy = y + (sprite_get_yoffset(art) - sprite_get_height(art) * 0.5) * sc;
    draw_sprite_ext(art, 0, ox, oy, f * sc, sc, 0, image_blend, image_alpha);
} else {
    draw_self();
}

// Shield health bar
var bar_width = 32;
var bar_height = 5;

var bar_x = x - bar_width / 2;
var bar_y = bbox_top - 12;

var health_percent = clamp(
    shield_health / shield_max_health,
    0,
    1
);

// Background
draw_set_color(c_black);
draw_rectangle(
    bar_x,
    bar_y,
    bar_x + bar_width,
    bar_y + bar_height,
    false
);

// Remaining shield health
draw_set_color(c_aqua);
draw_rectangle(
    bar_x,
    bar_y,
    bar_x + bar_width * health_percent,
    bar_y + bar_height,
    false
);

draw_set_color(c_white);

if (instance_exists(owner) && owner.object_index == obj_ShieldTrooper_Melee && owner.melee_debug_hitbox) {
    draw_set_color(c_aqua);
    draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, true);
    draw_set_color(c_white);
}
