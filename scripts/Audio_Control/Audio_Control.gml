// ==========================================================
// AUDIO CONTROL: music and sound effects
// Code outside of functions runs once when the game starts.
// ==========================================================

global.music_instance = -1;   // the music that is currently playing
global.footstep_instance = -1;   // the footstep sound that is currently playing
global.music_asset    = -1;   // which track it is
global.music_base_gain = 1;
global.sfx_voices = [];
ini_open("vos_audio.ini");
global.vol_master = clamp(ini_read_real("Audio", "Master", 1), 0, 1);
global.vol_music = clamp(ini_read_real("Audio", "Music", 1), 0, 1);
global.vol_sfx = clamp(ini_read_real("Audio", "SFX", 1), 0, 1);
global.vol_muted = ini_read_real("Audio", "Muted", 0) != 0;
ini_close();
audio_master_gain(global.vol_muted ? 0 : global.vol_master);



/// Plays a looping music track. If that track is already playing,
/// it keeps going instead of restarting (so it carries between rooms).
function play_music(_sound, _volume = 1)
{
    if (global.music_asset == _sound
        && global.music_instance != -1
        && audio_is_playing(global.music_instance))
    {
        global.music_base_gain = _volume;
        audio_sound_gain(global.music_instance, _volume * global.vol_music, 0);
        return;
    }

    stop_music();

    global.music_instance = audio_play_sound(_sound, 100, true);
    global.music_base_gain = _volume;
    audio_sound_gain(global.music_instance, _volume * global.vol_music, 0);
    global.music_asset = _sound;
}


/// Stops whatever music is playing.
function stop_music()
{
    if (global.music_instance != -1 && audio_is_playing(global.music_instance))
    {
        audio_stop_sound(global.music_instance);
    }

    global.music_instance = -1;
    global.music_asset    = -1;
}


/// Button click sound.
function play_click()
{
    play_sfx(snd_button_click, 10, false);
}


/// Laser shot sound. Use a lower volume for enemy shots.
function play_laser(_volume = 1)
{
    var _snd = play_sfx(snd_laser, 10, false, _volume);
    audio_sound_pitch(_snd, random_range(0.95, 1.05));   // slight variety
}

/// Call every step from obj_Player. Loops snd_walking while the player is
/// walking on the ground, at double speed while sprinting.
function player_footsteps()
{
    var _on_ground = place_meeting(x, y + 1, obj_Platform)
                  || place_meeting(x, y + 1, par_Enemy);

    // Moved sideways this step (so pushing into a wall stays silent)
    var _walking = _on_ground && !is_crouching && (x != xprevious);

    if (_walking)
    {
        if (global.footstep_instance == -1
            || !audio_is_playing(global.footstep_instance))
        {
            global.footstep_instance = play_sfx(snd_walking, 5, true);
        }

        // Pitch 2 plays the sound twice as fast
        audio_sound_pitch(global.footstep_instance, is_sprinting ? 2 : 1);
    }
    else
    {
        stop_footsteps();
    }
}


/// Stops the footsteps.
function stop_footsteps()
{
    if (global.footstep_instance != -1)
    {
        audio_stop_sound(global.footstep_instance);
        global.footstep_instance = -1;
    }
}

function audio_prune_voices() {
    var kept = [];
    for (var i = 0; i < array_length(global.sfx_voices); i++) {
        var v = global.sfx_voices[i];
        if (audio_is_playing(v.voice)) array_push(kept, v);
    }
    global.sfx_voices = kept;
}
function play_sfx(_asset, _priority, _loop, _gain = 1) {
    audio_prune_voices();
    var voice = audio_play_sound(_asset, _priority, _loop);
    audio_sound_gain(voice, _gain * global.vol_sfx, 0);
    array_push(global.sfx_voices, {voice: voice, base_gain: _gain});
    return voice;
}
function audio_apply_settings() {
    audio_master_gain(global.vol_muted ? 0 : global.vol_master);
    if (global.music_instance != -1 && audio_is_playing(global.music_instance))
        audio_sound_gain(global.music_instance, global.music_base_gain * global.vol_music, 0);
    audio_prune_voices();
    for (var i = 0; i < array_length(global.sfx_voices); i++) {
        var v = global.sfx_voices[i];
        audio_sound_gain(v.voice, v.base_gain * global.vol_sfx, 0);
    }
}
function audio_save_settings() {
    ini_open("vos_audio.ini");
    ini_write_real("Audio", "Master", global.vol_master);
    ini_write_real("Audio", "Music", global.vol_music);
    ini_write_real("Audio", "SFX", global.vol_sfx);
    ini_write_real("Audio", "Muted", global.vol_muted);
    ini_close();
}
function audio_ui_layout(_w, _h) {
    var k = min(_w / 900, _h / 650) * 0.5;
    return {k:k, cx:_w/2, cy:_h/2};
}
function audio_ui_value(_i) {
    switch (_i) { case 0: return global.vol_master; case 1: return global.vol_music; case 2: return global.vol_sfx; }
    return 0;
}
function audio_ui_set(_i, _v) {
    _v = clamp(round(_v * 20) / 20, 0, 1);
    if (audio_ui_value(_i) == _v) return;
    switch (_i) { case 0: global.vol_master = _v; break; case 1: global.vol_music = _v; break; case 2: global.vol_sfx = _v; break; }
    audio_apply_settings(); audio_save_settings();
}
// Called by either menu. Returns true when Back is activated.
function audio_ui_step(_w, _h, _mx, _my) {
    var l = audio_ui_layout(_w,_h);
    var xx = (_mx-l.cx)/l.k, yy = (_my-l.cy)/l.k;
    var click = mouse_check_button_pressed(mb_left);
    if (keyboard_check_pressed(vk_escape)) { audio_drag = -1; return true; }
    if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"))) audio_selected = (audio_selected+5) mod 6;
    if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"))) audio_selected = (audio_selected+1) mod 6;
    if (audio_selected < 3) {
        if (keyboard_check_pressed(vk_left)) audio_ui_set(audio_selected,audio_ui_value(audio_selected)-0.05);
        if (keyboard_check_pressed(vk_right)) audio_ui_set(audio_selected,audio_ui_value(audio_selected)+0.05);
    }
    if (click) {
        for (var i=0;i<3;i++) {
            if (abs(yy-(-110+i*60)) <= 25 && xx >= -65 && xx <= 285) { audio_drag=i; audio_selected=i; }
        }
        for (var i=3;i<6;i++) {
            if (abs(yy-(90+(i-3)*46)) <= 19 && abs(xx)<=280) audio_selected=i;
        }
    }
    if (audio_drag >= 0 && mouse_check_button(mb_left)) audio_ui_set(audio_drag,(xx+50)/300);
    if (!mouse_check_button(mb_left)) audio_drag=-1;
    var activate = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space);
    if (click && audio_selected>=3 && abs(yy-(90+(audio_selected-3)*46))<=19 && abs(xx)<=280) activate=true;
    if (activate) {
        switch(audio_selected) {
            case 3: global.vol_muted=!global.vol_muted; break;
            case 4: global.vol_master=1; global.vol_music=1; global.vol_sfx=1; global.vol_muted=false; break;
            case 5: audio_drag=-1; return true;
            default: return false;
        }
        audio_apply_settings(); audio_save_settings(); play_click();
    }
    return false;
}
function audio_ui_draw(_w,_h) {
    var l=audio_ui_layout(_w,_h), k=l.k, cx=l.cx, cy=l.cy;
    var cyan=make_color_rgb(65,211,234), gold=make_color_rgb(245,190,75);
    draw_set_alpha(1); draw_set_color(make_color_rgb(8,22,38));
    draw_rectangle(cx-410*k,cy-235*k,cx+410*k,cy+235*k,false);
    draw_set_color(cyan); draw_rectangle(cx-410*k,cy-235*k,cx+410*k,cy+235*k,true);
    draw_set_font(fnt_menu); draw_set_halign(fa_center); draw_set_valign(fa_middle);
    draw_set_color(gold); draw_text_transformed(cx,cy-190*k,"AUDIO SETTINGS",k,k,0);
    var names=["MASTER","MUSIC","SOUND EFFECTS"];
    for(var i=0;i<3;i++) {
        var yy=cy+(-110+i*60)*k, v=audio_ui_value(i);
        draw_set_halign(fa_left); draw_set_color(audio_selected==i?gold:c_white);
        draw_text_transformed(cx-365*k,yy,names[i],0.7*k,0.7*k,0);
        draw_set_color(make_color_rgb(35,58,75)); draw_rectangle(cx-50*k,yy-6*k,cx+250*k,yy+6*k,false);
        draw_set_color(cyan); draw_rectangle(cx-50*k,yy-6*k,cx+(-50+300*v)*k,yy+6*k,false);
        draw_set_color(audio_selected==i?gold:c_white); draw_circle(cx+(-50+300*v)*k,yy,10*k,false);
        draw_text_transformed(cx+280*k,yy,string(round(v*100))+"%",0.7*k,0.7*k,0);
    }
    draw_set_halign(fa_center);
    var actions=[global.vol_muted?"MUTE ALL: ON":"MUTE ALL: OFF","RESET DEFAULTS","BACK"];
    for(var i=0;i<3;i++) {
        var yy=cy+(90+i*46)*k;
        draw_set_color(audio_selected==i+3?gold:cyan); draw_rectangle(cx-280*k,yy-19*k,cx+280*k,yy+19*k,true);
        draw_text_transformed(cx,yy,actions[i],0.7*k,0.7*k,0);
    }
    draw_set_color(c_white); draw_text_transformed(cx,cy+215*k,"ARROWS / MOUSE | ESC: BACK",0.55*k,0.55*k,0);
    draw_set_font(-1); draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_alpha(1);
}
