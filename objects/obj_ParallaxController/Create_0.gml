
// ========================================
// FAR BACKGROUND PARALLAX
// ========================================

parallax_enabled = (room == Test_Room);

// Adjustable movement speeds
parallax_x = 0.20;
parallax_y = 0.10;

// Additional positioning offsets
parallax_offset_x = 0;
parallax_offset_y = 40;

// Get the far background layer
far_layer = layer_get_id("Far_Parallax");

if (far_layer == -1)
{
    parallax_enabled = false;
}

far_start_x = 0;
far_start_y = 0;

if (parallax_enabled)
{
    far_start_x = layer_get_x(far_layer);
    far_start_y = layer_get_y(far_layer);
}
