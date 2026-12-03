event_inherited();
target_room = Test_Room;
target_x = 95;
target_y = 400;
interaction_label = "Proceed to next level";
on_interact = function() {
    if (target_room == noone) return;
    global.vos_spawn_pending = false;
    room_goto(target_room);
};
