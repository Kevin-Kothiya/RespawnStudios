
/// obj_TrooperShield - Draw Event

draw_self();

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
