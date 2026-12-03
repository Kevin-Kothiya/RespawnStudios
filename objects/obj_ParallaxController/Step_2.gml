
// ========================================
// UPDATE FAR BACKGROUND PARALLAX
// ========================================

if (!parallax_enabled)
{
    exit;
}

var cam = view_camera[0];

if (cam == -1)
{
    exit;
}

// Current camera position
var cx = camera_get_view_x(cam);
var cy = camera_get_view_y(cam);

// Calculate background displacement
var px = far_start_x
    + cx * (1 - parallax_x)
    + parallax_offset_x;

var py = far_start_y
    + cy * (1 - parallax_y)
    + parallax_offset_y;

// Move both far background sprites together
layer_x(far_layer, round(px));
layer_y(far_layer, round(py));
