var gw = display_get_gui_width();
var gh = display_get_gui_height();
var k = min(gw / 1920, gh / 1080);
var ox = (gw - 1920*k)/2;
var oy = (gh - 1080*k)/2;
var sc = scenes[scene_index];
var t = clamp(scene_timer / sc.duration, 0, 1);
var eased = t*t*(3-2*t);
var gold = make_color_rgb(235,183,70);
var old_font = draw_get_font();
draw_set_alpha(1);
draw_set_color(c_black);
draw_rectangle(0,0,gw,gh,false);
if (sc.sprite != -1) {
    var sw = sprite_get_width(sc.sprite);
    var sh = sprite_get_height(sc.sprite);
    // Fit the entire illustration into the image area at the start.
    var z = min(1920/sw, 840/sh)*lerp(1,sc.zoom_end,eased)*k;
    var cx = ox + (960+sc.pan_x*eased)*k;
    var cy = oy + (450+sc.pan_y*eased)*k;
    if (scene_index == 3) { cx += sin(scene_timer*22)*2*k; }
    // Account for the imported sprite origins (top left).
    draw_sprite_ext(sc.sprite,0,cx-sw*z/2+sprite_get_xoffset(sc.sprite)*z,cy-sh*z/2+sprite_get_yoffset(sc.sprite)*z,z,z,0,c_white,1);
    if (scene_index == 2) {
        draw_set_color(c_red);
        draw_set_alpha((sin(scene_timer*4)+1)*0.035);
        draw_rectangle(ox,oy+30*k,ox+1920*k,oy+870*k,false);
        draw_set_alpha(1);
    }
    // Subtle drifting motes in the peaceful and occupied city scenes.
    if (scene_index == 0 || scene_index == 4) {
        draw_set_color(scene_index == 0 ? gold : c_red);
        draw_set_alpha(0.45);
        for (var i=0;i<22;i++) {
            var xx = (i*173 + scene_timer*(12+i mod 5)) mod 1920;
            var yy = (i*97 + scene_timer*18) mod 840;
            draw_circle(ox+xx*k,oy+(30+yy)*k,2*k,false);
        }
        draw_set_alpha(1);
    }
}
// Matte bars also mask the edges of the moving illustration.
draw_set_color(c_black);
draw_rectangle(0,0,gw,oy+30*k,false);
draw_rectangle(0,oy+870*k,gw,gh,false);
draw_rectangle(0,0,ox,gh,false);
draw_rectangle(ox+1920*k,0,gw,gh,false);
draw_set_font(fnt_menu);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(gold);
if (sc.sprite == -1) {
    draw_set_halign(fa_center);
    draw_text_transformed(ox+960*k,oy+340*k,"THE RESISTANCE BEGINS",1.6*k,1.6*k,0);
    draw_set_halign(fa_left);
}
draw_text_transformed(ox+65*k,oy+880*k,"VOS ARCHIVES",0.8*k,0.8*k,0);
draw_set_color(c_white);
var txt = string_copy(sc.narration,1,floor(scene_timer*45));
draw_text_ext_transformed(ox+65*k,oy+922*k,txt,48,1790,k,k,0);
draw_set_color(c_ltgray);
draw_text_transformed(ox+65*k,oy+1040*k,"SPACE / ENTER - Continue",0.65*k,0.65*k,0);
draw_set_halign(fa_right);
draw_text_transformed(ox+1855*k,oy+1040*k,"ESC - Skip cutscene",0.65*k,0.65*k,0);
draw_set_color(c_black);
draw_set_alpha(transitioning ? clamp(transition_timer/fade_duration,0,1) : 1-clamp(scene_timer/fade_duration,0,1));
draw_rectangle(0,0,gw,gh,false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_font(old_font);
