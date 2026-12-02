// Gungler enters Enrage Mode at 50% health
if (object_index == Obj_corruptGungler && !is_enraged && total_health <= 50) {
    is_enraged = true;
    image_blend = c_red;
}

if (instance_exists(obj_player)) {

    var player_distance = point_distance(x, y, obj_player.x, obj_player.y);

    // Mastiff dash behavior
    if (object_index == Obj_corruptMastiff) {

        // Reduce cooldown
        if (dash_cooldown > 0) {
            dash_cooldown--;
        }

        // Continue dashing
        if (is_dashing) {

            x += lengthdir_x(dash_speed, dash_direction);
            y += lengthdir_y(dash_speed, dash_direction);

            dash_timer--;

            if (dash_timer <= 0) {
                is_dashing = false;
                dash_cooldown = dash_cooldown_duration;
            }
        }

        // Start a dash when detecting the player
        else if (player_distance <= detection_radius && dash_cooldown <= 0) {

            is_chasing = true;
            is_dashing = true;

            dash_direction = point_direction(x, y, obj_player.x, obj_player.y);
            dash_timer = dash_duration;
        }
    }

    // Start chasing when player is close enough
    if (!is_chasing && player_distance <= detection_radius) {
        is_chasing = true;
    }
	
	// Aphids and Mastiffs face their movement direction
	if (object_index == Obj_corruptAphids || object_index == Obj_corruptMastiff) {

	    if (is_chasing || is_dashing) {
	        image_angle = point_direction(x, y, obj_player.x, obj_player.y) - 90;
	    }
	    else {
	        image_angle = roam_direction - 90;
	    }
	}

    // Stop chasing when player gets too far away
    if (is_chasing && player_distance > chase_limit) {
        is_chasing = false;
        is_dashing = false;
        roam_timer = 0;
        roam_direction = irandom(359);
    }

    if (is_dashing && object_index == Obj_corruptMastiff) {
        // Dash movement is handled above.
    }
    else if (is_chasing) {

        // Chase player
        direction = point_direction(x, y, obj_player.x, obj_player.y);

        var current_speed = base_speed;

		if (object_index == Obj_corruptGungler && is_enraged) {
		    current_speed = base_speed * 1.5;
		}

		x += lengthdir_x(current_speed, direction);
		y += lengthdir_y(current_speed, direction);

    }
    else {

        // Random roaming
        roam_timer++;

        if (roam_timer >= roam_duration) {
            roam_timer = 0;
            roam_direction = irandom(359);
        }

        var current_roam_speed = move_speed;

		if (object_index == Obj_corruptGungler && is_enraged) {
		    current_roam_speed = move_speed * 1.5;
		}

		x += lengthdir_x(current_roam_speed, roam_direction);
		y += lengthdir_y(current_roam_speed, roam_direction);
    }
}