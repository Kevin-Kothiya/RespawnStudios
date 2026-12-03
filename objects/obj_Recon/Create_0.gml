/// Recon - training instructor
 event_inherited();
 image_xscale = 0.65;
 image_yscale = 0.65;
 image_blend = c_white;
 interaction_label = "Talk to Recon";
 sprite_index = spr_Recon_Idle;
 image_index = 0;
 image_speed = 1;
 is_interacting = false;
 mask_index = spr_Radar;
 on_interact = function() {
     if (!instance_exists(obj_DialogueManager)) return;
     var lines = [
         "Vector, I'm Recon. Before you leave, let's go over your controls.",
         "Move left with A or Left Arrow, and right with D or Right Arrow. Jump with W, Up Arrow or Space.",
         "Hold Shift while moving to sprint. Hold S, Down Arrow or Ctrl to crouch. Use W to climb ladders.",
         "Press 1 for your rifle, 2 for your blade, or Q to switch. Aim with the mouse and left-click to attack.",
         "Press G to throw a grenade. Hold G longer to throw farther, then release. Aim left or right with the mouse.",
         "Jump toward a wall while holding the direction key. While touching it, press W or Space again to wall jump.",
         "Practice shooting the targets. Watch for mines, explosive barrels and barbed wire.",
         "Reach the exit and head to the refuge. Everyone is counting on you, Vector. Go help them."
     ];
     is_interacting = true;
     sprite_index = spr_Recon_Talk;
     image_index = 0;
     image_speed = 1;
     obj_DialogueManager.start_dialogue("Recon", lines, id);
 };
