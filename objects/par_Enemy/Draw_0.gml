
// ========================================
// MODULAR ENEMY DRAWING
// ========================================

// Preserve original rendering for other enemies
if (!enemy_rig_enabled)
{
    draw_self();
    exit;
}

// Fallback if sprites have not been imported
if (!sprite_exists(enemy_spr_idle)
    || !sprite_exists(enemy_spr_run)
    || !sprite_exists(enemy_spr_head)
    || !sprite_exists(enemy_spr_arm))
{
    draw_self();
    exit;
}

// ========================================
// 1. BODY POSITION
// ========================================

var f = enemy_face;
var sc = enemy_rig_scale;

var cx = (bbox_left + bbox_right) * 0.5;
var foot = bbox_bottom + 1;

var body_x = cx + f * enemy_body_offset_x;
var body_y = foot + enemy_body_offset_y;

// ========================================
// 2. BODY AND RUNNING ANIMATION
// ========================================

var body_sprite = enemy_spr_idle;
var body_frame = 0;

if (enemy_is_moving)
{
    body_sprite = enemy_spr_run;
    body_frame = floor(enemy_run_frame);
}

var body_scale = sc;
if (object_index == obj_EnemyHeavy || object_index == obj_Enemy || object_index == obj_Enemy_1)
    body_scale = enemy_is_moving ? enemy_run_scale : enemy_idle_scale;

draw_sprite_ext(
    body_sprite,
    body_frame,
    body_x,
    body_y,
    f * body_scale,
    body_scale,
    0,
    c_white,
    image_alpha
);

// ========================================
// 3. HEAD ROTATION
// ========================================

var neck_x = cx + f * enemy_neck_offset_x;
var neck_y = bbox_bottom + enemy_neck_offset_y;

draw_sprite_ext(
    enemy_spr_head,
    0,
    neck_x,
    neck_y,
    f * sc * enemy_head_scale,
    sc * enemy_head_scale,
    enemy_head_angle * f,
    c_white,
    image_alpha
);

// ========================================
// 4. RIFLE ROTATION
// ========================================

var shoulder_x = cx
    + f * enemy_shoulder_offset_x;

var shoulder_y = bbox_bottom
    + enemy_shoulder_offset_y;

var aim_angle = enemy_aim * f;

// Apply recoil along the rifle axis
var recoil_x = f * lengthdir_x(
    enemy_recoil, enemy_aim
);

var recoil_y = lengthdir_y(
    enemy_recoil, enemy_aim
);

var arm_x = shoulder_x - recoil_x;
var arm_y = shoulder_y - recoil_y;

draw_sprite_ext(
    enemy_spr_arm,
    0,
    arm_x,
    arm_y,
    f * sc * enemy_arm_scale,
    sc * enemy_arm_scale,
    aim_angle,
    c_white,
    image_alpha
);

// ========================================
// 5. DEBUG PIVOT POINTS
// ========================================

if (enemy_rig_debug)
{
    // Body origin
    draw_set_color(c_lime);
    draw_circle(body_x, body_y, 3, false);

    // Neck pivot
    draw_set_color(c_yellow);
    draw_circle(neck_x, neck_y, 3, false);

    // Shoulder pivot
    draw_set_color(c_aqua);
    draw_circle(shoulder_x, shoulder_y, 3, false);

	// Rifle muzzle
	var muzzle = enemy_get_muzzle();

	var mx = muzzle.x;
	var my = muzzle.y;

    draw_set_color(c_red);
    draw_circle(mx, my, 3, false);

    // Original collision box
    draw_set_color(c_lime);
    draw_rectangle(
        bbox_left,
        bbox_top,
        bbox_right,
        bbox_bottom,
        true
    );

    draw_set_color(c_white);
}
