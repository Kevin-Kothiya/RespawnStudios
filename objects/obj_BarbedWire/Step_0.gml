if (global.game_paused) exit;
wire_cooldown = max(0, wire_cooldown - 1);
var p = instance_place(x,y,obj_Player);
if (p != noone && wire_cooldown <= 0) {
 p.player_health = max(0,p.player_health-wire_damage);
 wire_cooldown = wire_interval;
}
