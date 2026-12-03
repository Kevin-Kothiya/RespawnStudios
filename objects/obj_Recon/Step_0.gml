
/// Recon animation controller

var talking = false;

if (instance_exists(obj_DialogueManager)) {
    talking = obj_DialogueManager.dialogue_visible
        && obj_DialogueManager.dialogue_source == id;
}

is_interacting = talking;

// Select the appropriate animation
var next_sprite = talking ? spr_Recon_Talk : spr_Recon_Idle;

// Only reset the animation when switching sprites
if (sprite_index != next_sprite) {
    sprite_index = next_sprite;
    image_index = 0;
}

// Allow animation to play
image_speed = 1;
