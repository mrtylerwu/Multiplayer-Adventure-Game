total_health = hp
total_speed = base_speed
total_damage = dmg


is_chasing = false;
move_speed = 2;

// Roaming behavior
roam_direction = irandom(359);
roam_timer = 0;
roam_duration = room_speed * 2;
detection_radius = 250;
chase_limit = 350;
