if (instance_exists(obj_player)) {

    var player_distance = point_distance(x, y, obj_player.x, obj_player.y);

    // Start chasing when player is close enough
    if (!is_chasing && player_distance <= detection_radius) {
        is_chasing = true;
    }

    // Stop chasing when player gets too far away
    if (is_chasing && player_distance > chase_limit) {
        is_chasing = false;
        roam_timer = 0;
        roam_direction = irandom(359);
    }

    if (is_chasing) {

        // Chase player
        direction = point_direction(x, y, obj_player.x, obj_player.y);

        x += lengthdir_x(base_speed, direction);
        y += lengthdir_y(base_speed, direction);

    }
    else {

        // Random roaming
        roam_timer++;

        if (roam_timer >= roam_duration) {
            roam_timer = 0;
            roam_direction = irandom(359);
        }

        x += lengthdir_x(move_speed, roam_direction);
        y += lengthdir_y(move_speed, roam_direction);
    }
}