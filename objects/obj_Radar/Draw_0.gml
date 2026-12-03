// Draw the active animation within the original Radar footprint.
var sw = sprite_get_width(sprite_index);
var sh = sprite_get_height(sprite_index);
var ow = sprite_get_width(spr_Radar);
var oh = sprite_get_height(spr_Radar);
var k = min(ow / sw, oh / sh);
var sx = k * image_xscale;
var sy = k * image_yscale;
// Align the bottom centre to the original sprite, preserving room placement.
var dx = x + (ow / 2 - sprite_get_xoffset(spr_Radar)) * image_xscale
    - (sw / 2 - sprite_get_xoffset(sprite_index)) * sx;
var dy = y + (oh - sprite_get_yoffset(spr_Radar)) * image_yscale
    - (sh - sprite_get_yoffset(sprite_index)) * sy;
draw_sprite_ext(sprite_index, image_index, dx, dy, sx, sy, image_angle, image_blend, image_alpha);
