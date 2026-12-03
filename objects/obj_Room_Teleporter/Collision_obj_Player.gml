// Tutorial exit: use the new room's player instance, not the old one.
if (other.tutorial && target_room != noone)
{
    global.vos_spawn_pending = false;
    room_goto(target_room);
}
