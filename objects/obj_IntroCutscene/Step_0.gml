var dt = min(delta_time / 1000000, 0.1);
if (keyboard_check_pressed(vk_escape)) {
    room_goto(Tutorial_Level);
    exit;
}
if (transitioning) {
    transition_timer += dt;
    if (transition_timer >= fade_duration) {
        if (leaving) { room_goto(Tutorial_Level); exit; }
        scene_index++;
        scene_timer = 0;
        transitioning = false;
    }
    exit;
}
scene_timer += dt;
var advance = keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter);
if (advance && scene_timer * 45 < string_length(scenes[scene_index].narration)) {
    scene_timer = max(scene_timer, string_length(scenes[scene_index].narration) / 45);
    advance = false;
}
if (advance || scene_timer >= scenes[scene_index].duration) {
    transitioning = true;
    transition_timer = 0;
    leaving = scene_index == array_length(scenes) - 1;
}
