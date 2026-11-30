/// obj_Turret_Gun_2 - Draw GUI
// Health bar, only shown once the turret has been hit
if (turret_dead) exit;
if (turret_health >= turret_max_health) exit;
if (!instance_exists(base)) exit;

// Where to draw it in the room: centred above the turret
var _wx = (base.bbox_left + base.bbox_right) / 2;
var _wy = min(base.bbox_top, y - muzzle_dist) - 30;

// Convert room coordinates to GUI coordinates
var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

var _cam_x = 0;
var _cam_y = 0;
var _cam_w = room_width;
var _cam_h = room_height;

if (view_enabled && view_visible[0])
{
    var _cam = view_camera[0];
    _cam_x = camera_get_view_x(_cam);
    _cam_y = camera_get_view_y(_cam);
    _cam_w = camera_get_view_width(_cam);
    _cam_h = camera_get_view_height(_cam);
}

var _sx = _gw / _cam_w;
var _sy = _gh / _cam_h;

var _bar_w = 120 * _sx;
var _bar_h = 12 * _sy;
var _x1 = (_wx - _cam_x) * _sx - _bar_w / 2;
var _y1 = (_wy - _cam_y) * _sy;
var _frac = turret_health / turret_max_health;

draw_set_color(c_black);
draw_rectangle(_x1 - 2, _y1 - 2, _x1 + _bar_w + 2, _y1 + _bar_h + 2, false);
draw_set_color(make_color_rgb(70, 0, 0));
draw_rectangle(_x1, _y1, _x1 + _bar_w, _y1 + _bar_h, false);
draw_set_color(c_red);
draw_rectangle(_x1, _y1, _x1 + _bar_w * _frac, _y1 + _bar_h, false);
draw_set_color(c_white);
draw_rectangle(_x1 - 2, _y1 - 2, _x1 + _bar_w + 2, _y1 + _bar_h + 2, true);