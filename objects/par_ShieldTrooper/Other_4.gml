/// par_ShieldTrooper - Room Start Event

if (!instance_exists(shield_instance)) {

    shield_instance = instance_create_layer(
        x,
        y,
        layer,
        obj_TrooperShield
    );

    shield_instance.owner = id;
}