var contact_damage = dmg;

if (object_index == Obj_corruptGungler && is_enraged) {
    contact_damage = dmg * 1.5;
}

if (other.damage_timer <= 0) {

    other.hp = max(0, other.hp - contact_damage);
    other.damage_timer = other.damage_cooldown;
}