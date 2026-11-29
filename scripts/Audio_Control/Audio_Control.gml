// ==========================================================
// AUDIO CONTROL: music and sound effects
// Code outside of functions runs once when the game starts.
// ==========================================================

global.music_instance = -1;   // the music that is currently playing
global.music_asset    = -1;   // which track it is


/// Plays a looping music track. If that track is already playing,
/// it keeps going instead of restarting (so it carries between rooms).
function play_music(_sound, _volume = 1)
{
    if (global.music_asset == _sound
        && global.music_instance != -1
        && audio_is_playing(global.music_instance))
    {
        return;
    }

    stop_music();

    global.music_instance = audio_play_sound(_sound, 100, true);
    audio_sound_gain(global.music_instance, _volume, 0);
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
    audio_play_sound(snd_button_click, 10, false);
}


/// Laser shot sound. Use a lower volume for enemy shots.
function play_laser(_volume = 1)
{
    var _snd = audio_play_sound(snd_laser, 10, false);
    audio_sound_gain(_snd, _volume, 0);
    audio_sound_pitch(_snd, random_range(0.95, 1.05));   // slight variety
}