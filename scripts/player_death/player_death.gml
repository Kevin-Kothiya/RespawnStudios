/// @function player_death()
/// @description Call every step from obj_Player. When health reaches 0,
///              remember the level and go to the Death Screen.
function player_death()
{
    // Still alive
    if (player_health > 0) return;

    // Remember which level to restart from the Death Screen
    global.death_room = room;

    room_goto(Death_Screen);
}