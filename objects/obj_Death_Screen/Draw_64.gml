var gw = display_get_gui_width();
var gh = display_get_gui_height();
var cx = gw * 0.5;
var cy = gh * 0.5;

// Same colours as the pause menu
var navy  = make_color_rgb(8, 22, 38);
var cyan  = make_color_rgb(65, 211, 234);
var gold  = make_color_rgb(245, 190, 75);
var muted = make_color_rgb(125, 157, 174);
var red   = make_color_rgb(220, 50, 50);

// Black background
draw_set_alpha(1);
draw_set_color(c_black);
draw_rectangle(0, 0, gw, gh, false);

draw_set_font(fnt_menu);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// Title
draw_set_color(red);
draw_text_transformed(cx, cy - 210, "YOU DIED", 2.5, 2.5, 0);

draw_set_color(muted);
draw_text(cx, cy - 120, "Vector's systems have shut down.");

// Buttons
var start_y = cy - 40;
for (var i = 0; i < array_length(labels); i++)
{
    var bx1 = cx - btn_w * 0.5;
    var by1 = start_y + i * (btn_h + btn_gap);
    var bx2 = bx1 + btn_w;
    var by2 = by1 + btn_h;
    var active = (i == selected);

    draw_set_color(active ? make_color_rgb(25, 65, 84) : navy);
    draw_rectangle(bx1, by1, bx2, by2, false);

    draw_set_color(active ? gold : cyan);
    draw_rectangle(bx1, by1, bx2, by2, true);

    draw_set_color(active ? gold : c_white);
    draw_text(cx, (by1 + by2) * 0.5, labels[i]);
}

// Reset draw settings
draw_set_font(-1);
draw_set_color(c_white);
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);