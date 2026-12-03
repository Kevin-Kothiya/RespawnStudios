
/// obj_DialogueManager - Step Event

global.dialogue_just_closed = false;

if (!dialogue_visible) exit;

// Don't advance dialogue while paused
if (variable_global_exists("game_paused"))
{
    if (global.game_paused) exit;
}

// Walking away cancels the conversation without completing Radar objectives.
if (dialogue_source != noone) {
    var p = instance_find(obj_Player,0);
    if (!instance_exists(dialogue_source) || p == noone || point_distance(p.x,p.y,dialogue_source.x,dialogue_source.y) > p.interact_distance + 40) {
        dialogue_visible = false;
        global.dialogue_active = false;
        global.dialogue_just_closed = true;
        dialogue_source = noone;
        if (instance_exists(obj_ObjectiveManager)) with (obj_ObjectiveManager) {
            waiting_for_radar_dialogue = false;
            radar_dialogue_seen_open = false;
        }
        exit;
    }
}
// Ignore the same key press that opened dialogue
if (dialogue_just_opened)
{
    dialogue_just_opened = false;
    exit;
}

// Advance dialogue with E or Enter
if (keyboard_check_pressed(ord("E")) ||
    keyboard_check_pressed(vk_enter))
{
    dialogue_line_index++;

    // Close when all lines have been displayed
    if (dialogue_line_index >= array_length(dialogue_lines))
	{
    dialogue_visible = false;
    global.dialogue_active = false;
    global.dialogue_just_closed = true;
	}
}
