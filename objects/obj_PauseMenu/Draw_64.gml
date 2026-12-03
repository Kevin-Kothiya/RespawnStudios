/// obj_PauseMenu - Draw GUI Event
/// Stable version: frozen gameplay snapshot + dark overlay.
/// Once this works, use Draw_64_WITH_BLUR.gml for the blur shader.

var gw = display_get_gui_width();
var gh = display_get_gui_height();
var cx = gw * 0.5;
var cy = gh * 0.5;

var navy = make_color_rgb(8, 22, 38);
var panel = make_color_rgb(13, 32, 50);
var cyan = make_color_rgb(65, 211, 234);
var gold = make_color_rgb(245, 190, 75);
var muted = make_color_rgb(125, 157, 174);

// Draw the frozen gameplay behind the pause menu.
if (global.game_paused)
{
    if (surface_exists(pause_frame))
    {
        draw_set_color(c_white);
        draw_set_alpha(1);
        draw_surface_stretched(pause_frame, 0, 0, gw, gh);
    }

    // Darken the captured frame, but leave it visible.
    draw_set_color(c_black);
    draw_set_alpha(pause_overlay_alpha);
    draw_rectangle(0, 0, gw, gh, false);
    draw_set_alpha(1);
}

// Gear icon (always visible and clickable).
var gx = gw - 55;
var gy = 55;
var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);
var gear_hover = point_distance(mx, my, gx, gy) <= 30;

draw_set_color(navy);
draw_rectangle(gx - 31, gy - 31, gx + 31, gy + 31, false);

draw_set_color(gear_hover ? gold : cyan);
draw_rectangle(gx - 31, gy - 31, gx + 31, gy + 31, true);

for (var t = 0; t < 8; t++)
{
    var a = t * 45;
    var tx = gx + lengthdir_x(17, a);
    var ty = gy + lengthdir_y(17, a);
    draw_rectangle(tx - 5, ty - 5, tx + 5, ty + 5, false);
}

draw_circle(gx, gy, 16, false);
draw_set_color(navy);
draw_circle(gx, gy, 7, false);

if (global.game_paused && audio_panel) { audio_ui_draw(gw,gh); exit; }
if (global.game_paused && inventory_panel) {
    // Design coordinates scaled uniformly to fit the GUI.
    var k = min(1, (gw-32)/960, (gh-32)/580);
    var ix = cx-480*k, iy = cy-290*k;
    var rect = function(_x,_y,_w,_h,_c,_outline) {
        draw_set_color(_c); draw_rectangle(_x,_y,_x+_w,_y+_h,_outline);
    };
    draw_set_font(fnt_menu); draw_set_halign(fa_left); draw_set_valign(fa_middle);
    rect(ix,iy,960*k,580*k,navy,false);
    rect(ix,iy,960*k,580*k,muted,true);
    rect(ix,iy,960*k,65*k,panel,false);
    draw_set_color(gold); draw_text_transformed(ix+24*k,iy+32*k,"VECTOR  /  INVENTORY",0.95*k,0.95*k,0);
    var sx = ix+24*k, sy = iy+105*k, cell = 68*k;
    draw_set_color(muted); draw_text_transformed(sx,iy+84*k,"EQUIPMENT CASE",0.6*k,0.6*k,0);
    for (var rr=0;rr<5;rr++) for (var cc=0;cc<8;cc++) {
        rect(sx+cc*cell,sy+rr*cell,cell-3*k,cell-3*k,panel,false);
        rect(sx+cc*cell,sy+rr*cell,cell-3*k,cell-3*k,muted,true);
    }
    // Read-only equipment tiles; empty cells reserved for future items.
    rect(sx,sy,3*cell-3*k,2*cell-3*k,make_color_rgb(26,47,56),false);
    rect(sx,sy,3*cell-3*k,2*cell-3*k,gold,true);
    var blade_equipped = (array_length(pause_stats) > 3 && pause_stats[3] == "Weapon: Energy blade");
    var sp = blade_equipped ? spr_Inventory_Blade : spr_Inventory_Rifle;
    var ss = min(175*k/sprite_get_width(sp),85*k/sprite_get_height(sp));
    draw_sprite_ext(sp,0,sx+12*k+sprite_get_xoffset(sp)*ss,sy+8*k+sprite_get_yoffset(sp)*ss,ss,ss,0,c_white,1);
    draw_set_color(c_white); draw_text_transformed(sx+8*k,sy+113*k,(blade_equipped ? "BLADE / EQUIPPED" : "RIFLE / EQUIPPED"),0.48*k,0.48*k,0);
    rect(sx+3*cell,sy,cell-3*k,cell-3*k,navy,false);
    var gs = 34*k/max(sprite_get_width(spr_Gears),sprite_get_height(spr_Gears));
    draw_sprite_ext(spr_Gears,0,sx+3*cell+12*k+sprite_get_xoffset(spr_Gears)*gs,sy+5*k+sprite_get_yoffset(spr_Gears)*gs,gs,gs,0,c_white,1);
    draw_set_color(gold); draw_text_transformed(sx+3*cell+7*k,sy+51*k,string(inv_gears),0.5*k,0.5*k,0);
    var rx = ix+594*k;
    rect(rx,iy+82*k,342*k,448*k,panel,false);
    rect(rx,iy+82*k,342*k,448*k,muted,true);
    sp = spr_Vector_Idle;
    ss = min(95*k/sprite_get_width(sp),105*k/sprite_get_height(sp));
    draw_sprite_ext(sp,0,rx+14*k+sprite_get_xoffset(sp)*ss,iy+95*k+sprite_get_yoffset(sp)*ss,ss,ss,0,c_white,1);
    draw_set_color(gold); draw_text_transformed(rx+120*k,iy+110*k,"VECTOR",0.8*k,0.8*k,0);
    draw_set_color(c_white); draw_text_transformed(rx+120*k,iy+145*k,string(inv_hp)+" / 100 HP",0.6*k,0.6*k,0);
    rect(rx+120*k,iy+166*k,200*k,12*k,navy,false);
    rect(rx+120*k,iy+166*k,200*k*clamp(inv_hp/100,0,1),12*k,make_color_rgb(229,31,50),false);
    draw_set_color(cyan); draw_text_transformed(rx+16*k,iy+220*k,"STATUS / STATS",0.65*k,0.65*k,0);
    for (var j=2;j<array_length(pause_stats);j++) {
        draw_set_color(c_white); draw_text_transformed(rx+16*k,iy+(252+(j-2)*35)*k,pause_stats[j],0.58*k,0.58*k,0);
    }
    draw_set_color(muted); draw_text_transformed(sx,iy+478*k,(blade_equipped ? "BLADE EQUIPPED  |  ARMOR SLOT EMPTY" : "RIFLE EQUIPPED  |  ARMOR SLOT EMPTY"),0.55*k,0.55*k,0);
    draw_set_color(cyan); draw_text_transformed(sx,iy+550*k,"I / ESC / ENTER - CLOSE",0.65*k,0.65*k,0);
    draw_set_font(-1); draw_set_color(c_white); draw_set_halign(fa_left); draw_set_valign(fa_top);
    exit;
}
if (global.game_paused && controls_panel) {
    var k = min(1,(gw-32)/1000,(gh-32)/640);
    var xx = cx-500*k, yy = cy-320*k;
    draw_set_color(navy); draw_rectangle(xx,yy,xx+1000*k,yy+640*k,false);
    draw_set_color(cyan); draw_rectangle(xx,yy,xx+1000*k,yy+640*k,true);
    draw_set_font(fnt_menu); draw_set_halign(fa_left); draw_set_valign(fa_middle);
    draw_set_color(gold); draw_text_transformed(xx+28*k,yy+38*k,"CONTROLS  /  FIELD GUIDE",k,k,0);
    var groups = [
        ["MOVEMENT", "A / D or Left / Right", "Move", "W / Space / Up", "Jump", "Shift (hold)", "Sprint", "S / Ctrl / Down", "Crouch", "W", "Climb ladder"],
        ["COMBAT", "Mouse", "Aim", "Left click", "Attack / shoot", "1 / 2", "Rifle / blade", "Q", "Switch weapon", "G (hold, release)", "Throw grenade"],
        ["ADVANCED", "Jump toward a wall", "Jump again to wall jump", "Hold G longer", "Increase throw distance"],
        ["GENERAL", "E", "Interact / talk", "I", "Inventory", "Esc / F11", "Pause / fullscreen"]
    ];
    for (var i=0;i<4;i++) {
        var px=xx+(24+(i mod 2)*480)*k, py=yy+(78+(i div 2)*255)*k;
        var ph=(i<2?240:205)*k;
        draw_set_color(panel); draw_rectangle(px,py,px+472*k,py+ph,false);
        draw_set_color(muted); draw_rectangle(px,py,px+472*k,py+ph,true);
        var items=groups[i];
        draw_set_color(cyan); draw_text_transformed(px+14*k,py+22*k,items[0],0.75*k,0.75*k,0);
        for(var j=1;j<array_length(items);j+=2) {
            var ry=py+(58+((j-1) div 2)*34)*k;
            draw_set_color(gold); draw_text_transformed(px+14*k,ry,items[j],0.49*k,0.49*k,0);
            draw_set_color(c_white); draw_text_transformed(px+235*k,ry,items[j+1],0.49*k,0.49*k,0);
        }
    }
    draw_set_color(muted); draw_text_transformed(xx+24*k,yy+600*k,"ESC / ENTER - BACK",0.65*k,0.65*k,0);
    draw_set_color(panel); draw_rectangle(cx+350*k,cy+260*k,cx+470*k,cy+300*k,false);
    draw_set_color(cyan); draw_rectangle(cx+350*k,cy+260*k,cx+470*k,cy+300*k,true);
    draw_set_halign(fa_center); draw_text_transformed(cx+410*k,cy+280*k,"BACK",0.65*k,0.65*k,0);
    draw_set_font(-1); draw_set_color(c_white); draw_set_halign(fa_left); draw_set_valign(fa_top);
    exit;
}
// Pause panel and buttons.
if (global.game_paused)
{
    var pk = min(1,(gw-32)/520,(gh-32)/650);
    var x1 = cx - 230*pk;
    var y1 = cy - 310*pk;
    var x2 = cx + 230*pk;
    var y2 = cy + 325*pk;

    draw_set_color(panel);
    draw_rectangle(x1, y1, x2, y2, false);
    draw_set_color(cyan);
    draw_rectangle(x1, y1, x2, y2, true);

    draw_set_font(fnt_menu);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_set_color(gold);
    draw_text_transformed(cx,cy-270*pk,"PAUSED",pk,pk,0);
    draw_set_color(muted);
    draw_text_transformed(cx,cy-230*pk,"ESC TO RESUME",0.7*pk,0.7*pk,0);

    var start_y = cy - 190*pk;
    for (var i = 0; i < array_length(pause_labels); i++)
    {
        var bx1 = cx - pause_btn_w * pk * 0.5;
        var by1 = start_y + i * (pause_btn_h + pause_btn_gap)*pk;
        var bx2 = bx1 + pause_btn_w*pk;
        var by2 = by1 + pause_btn_h*pk;
        var active = (i == pause_selected);

        draw_set_color(active ? make_color_rgb(25, 65, 84) : navy);
        draw_rectangle(bx1, by1, bx2, by2, false);
        draw_set_color(active ? gold : muted);
        draw_rectangle(bx1, by1, bx2, by2, true);
        draw_set_color(active ? gold : c_white);
        draw_text_transformed(cx,(by1+by2)*0.5,pause_labels[i],0.75*pk,0.75*pk,0);
    }

    // Save confirmation
    if (save_msg_timer > 0)
    {
        draw_set_color(gold);
        draw_text_transformed(cx,cy+270*pk,save_msg,0.7*pk,0.7*pk,0);
    }

    draw_set_color(muted);
    draw_text_transformed(cx,cy+305*pk,"F11 - FULLSCREEN",0.65*pk,0.65*pk,0);
}

// Restore draw settings for other GUI objects.
draw_set_font(-1);
draw_set_color(c_white);
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
