show_debug_message("touch: dmg=" + string(dmg) + " timer=" + string(other.damage_timer)
    + " cd=" + string(other.damage_cooldown) + " hp=" + string(other.hp));
	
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

if (place_meeting(x, y, obj_player)) show_debug_message("overlapping player");