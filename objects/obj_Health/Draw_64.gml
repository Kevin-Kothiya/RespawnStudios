/// Vector health HUD (Draw GUI)
if (!instance_exists(obj_Player)) exit;
var hp_ratio = clamp(obj_Player.player_health / 100, 0, 1);
var hud_x = 20;
var hud_y = 20;
var hud_scale = min(1, display_get_gui_width() / 720);
var left = hud_x + 134 * hud_scale;
var top = hud_y + 28 * hud_scale;
var right = left + 206 * hud_scale * hp_ratio;
var bottom = hud_y + 53 * hud_scale;
draw_set_alpha(1);
draw_set_color(c_white);
draw_sprite_ext(spr_Health, 0, hud_x, hud_y, hud_scale, hud_scale, 0, c_white, 1);
if (hp_ratio > 0) {
    // Clip the slanted leading edge to the remaining health width.
    var bevel = min(6 * hud_scale, right - left);
    draw_set_color(make_color_rgb(229, 31, 50));
    draw_triangle(left, top + 10 * hud_scale, left + bevel, top, left + bevel, bottom, false);
    draw_triangle(left, top + 10 * hud_scale, left + bevel, bottom, left, bottom, false);
    draw_rectangle(left + bevel, top, right, bottom, false);
    draw_set_color(make_color_rgb(255, 99, 112));
    draw_rectangle(left + bevel, top, right, top + 2 * hud_scale, false);
}
draw_set_color(c_white);
draw_set_alpha(1);

// Currency counter, beside the health bar.
var gx = hud_x + (sprite_get_width(spr_Health) - sprite_get_xoffset(spr_Health) + 12)*hud_scale;
var gy = hud_y + 20.5*hud_scale;
var gs = 28*hud_scale/max(sprite_get_width(spr_Gears),sprite_get_height(spr_Gears));
draw_set_color(make_color_rgb(8,22,38));
draw_rectangle(gx,gy,gx+150*hud_scale,gy+40*hud_scale,false);
draw_set_color(make_color_rgb(65,211,234));
draw_rectangle(gx,gy,gx+150*hud_scale,gy+40*hud_scale,true);
draw_sprite_ext(spr_Gears,0,gx+8*hud_scale+sprite_get_xoffset(spr_Gears)*gs,gy+6*hud_scale+sprite_get_yoffset(spr_Gears)*gs,gs,gs,0,c_white,1);
draw_set_font(fnt_menu); draw_set_halign(fa_left); draw_set_valign(fa_middle); draw_set_color(c_white);
draw_text_transformed(gx+48*hud_scale,gy+20*hud_scale,string(obj_Player.player_gears),0.7*hud_scale,0.7*hud_scale,0);
draw_set_font(-1); draw_set_valign(fa_top);
