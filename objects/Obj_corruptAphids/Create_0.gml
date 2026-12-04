total_health = hp
max_health = hp;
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

// Mastiff dash behavior
dash_timer = 0;
dash_cooldown = 0;
dash_duration = room_speed * 0.4;
dash_cooldown_duration = room_speed * 3;
dash_speed = base_speed * 3;
dash_direction = 0;
is_dashing = false;

// Gungler enrage behavior
is_enraged = false;

keep_out = -1;

// Network synchronization targets
target_x = x;
target_y = y;
target_angle = image_angle;