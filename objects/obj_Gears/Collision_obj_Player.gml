if (global.game_paused) exit;
other.player_gears += 1;
if (instance_exists(obj_ObjectiveManager)) with (obj_ObjectiveManager) on_gear_collected();
instance_destroy();
