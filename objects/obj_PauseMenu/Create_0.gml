/// obj_PauseMenu - Create Event

// Initialize pause state for this gameplay room.
global.game_paused = false;

// Pause menu labels and selection.
pause_labels = ["RESUME", "SAVE GAME", "OPTIONS", "INVENTORY", "CONTROLS", "RESTART LEVEL", "MAIN MENU", "QUIT GAME"];
pause_selected = 0;

// Button layout (GUI pixels).
pause_btn_w = 300;
pause_btn_h = 38;
pause_btn_gap = 18;

// Mouse navigation.
last_mouse_x = -10000;
last_mouse_y = -10000;

// Centralized pause state.
pause_world_frozen = false;
pause_frame = -1; // Captured gameplay surface; -1 means none.

// Appearance.
pause_overlay_alpha = 0.45;
pause_blur_amount = 2.5; // Used by the optional shader version.

// Save support. Paused instances can't be read, so the player's health is
// copied here at the moment the game pauses.
pause_player_health = -1;
save_msg = "";
save_msg_timer = 0;

 audio_selected=0; audio_drag=-1;
audio_panel=false;

inventory_panel = false;
pause_stats = [];

inventory_direct = false;
inv_hp = 0; inv_gears = 0;

controls_panel = false;
