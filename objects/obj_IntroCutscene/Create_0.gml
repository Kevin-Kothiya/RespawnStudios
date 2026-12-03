scene_index = 0;
scene_timer = 0;
fade_duration = 0.65;
transitioning = false;
transition_timer = 0;
leaving = false;
scenes = [
 {sprite: spr_Intro_01, duration: 8, narration: "On VOS, robots lived in peace, devoted to art, philosophy and knowledge.", zoom_end: 1.10, pan_x: -45, pan_y: 0},
 {sprite: spr_Intro_02, duration: 8, narration: "Vector, one of the founding robots, was respected for his wisdom despite a faulty energy system.", zoom_end: 1.14, pan_x: 55, pan_y: 0},
 {sprite: spr_Intro_03, duration: 7, narration: "His energy system was failing. Soon, he would have only five days left to live.", zoom_end: 1.12, pan_x: 0, pan_y: 0},
 {sprite: spr_Intro_04, duration: 9, narration: "Humans arrived from a war-torn world, seeking Ferron, a resource that could produce oxygen from iron oxide.", zoom_end: 1.13, pan_x: -35, pan_y: 20},
 {sprite: spr_Intro_05, duration: 10, narration: "Negotiations failed. Robots were imprisoned, and the humans prepared to contact their fleet in five days.", zoom_end: 1.10, pan_x: 45, pan_y: 0},
 {sprite: -1, duration: 9, narration: "Vector fought back, seized a human weapon and escaped to an underground refuge. The resistance begins here.", zoom_end: 1, pan_x: 0, pan_y: 0}
];
play_music(snd_game_music, 0.6);
