// ==========================================================
// PLAYER PROGRESS: shared globals + save / load
// Code outside of functions runs once when the game starts.
// ==========================================================

// Name of the save file (stored in GameMaker's save area)
#macro SAVE_FILE "vos_save.json"

// Used by the death screen / restart
global.death_room       = noone;   // room the player died in
global.level_start_room = noone;   // room the current level began in
global.level_start_x    = 0;       // where the player began that level
global.level_start_y    = 0;

// Used by Continue / Load
global.load_pending     = false;   // true while a loaded save waits to be applied
global.load_health      = 100;


/// @function save_progress(_health)
/// @description Writes the current room and the given health to the save file.
/// @param {Real} _health  The player's current health
/// @returns {Bool} true if the save worked
function save_progress(_health)
{
    // Nothing worth saving in the menus, or if the player is dead
    if (room == Main_Menu || room == Death_Screen) return false;
    if (_health <= 0) return false;

    var _data = {
        room_name : room_get_name(room),
        health    : _health
        // To save more later, add fields here (e.g. gears : 3)
    };

    var _file = file_text_open_write(SAVE_FILE);
    if (_file == -1) return false;

    file_text_write_string(_file, json_stringify(_data));
    file_text_close(_file);
    return true;
}


/// @function has_save()
/// @returns {Bool} true if a save file exists
function has_save()
{
    return file_exists(SAVE_FILE);
}


/// @function load_progress()
/// @description Loads the save file and sends the player to the saved level.
/// @returns {Bool} true if a save was loaded, false if none/invalid
function load_progress()
{
    if (!file_exists(SAVE_FILE)) return false;

    var _file = file_text_open_read(SAVE_FILE);
    if (_file == -1) return false;
    var _json = file_text_read_string(_file);
    file_text_close(_file);

    var _data = undefined;
    try
    {
        _data = json_parse(_json);
    }
    catch (_error)
    {
        return false;
    }

    if (!is_struct(_data)) return false;
    if (!variable_struct_exists(_data, "room_name")) return false;
    if (!variable_struct_exists(_data, "health")) return false;

    var _room = asset_get_index(_data.room_name);
    if (_room == -1 || !room_exists(_room)) return false;

    // obj_Player applies this in its Create event once the room loads
    global.load_pending = true;
    global.load_health  = clamp(_data.health, 1, 100);

    room_goto(_room);
    return true;
}
