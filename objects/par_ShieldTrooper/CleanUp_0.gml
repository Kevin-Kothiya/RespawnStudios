/// par_ShieldTrooper - Clean Up Event

if (instance_exists(shield_instance)) {
    with (shield_instance) {
        instance_destroy();
    }
}