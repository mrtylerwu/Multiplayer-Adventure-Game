var contact_damage = dmg;

if (object_index == Obj_corruptGungler && is_enraged) {
    contact_damage = dmg * 1.5;
}

if (obj_player.hp <= contact_damage) {
    instance_destroy(obj_player);
}

if (other.damage_timer <= 0)
{
    other.hp -= contact_damage;
    other.damage_timer = other.damage_cooldown;
}