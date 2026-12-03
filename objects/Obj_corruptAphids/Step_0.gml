
// Gungler enters Enrage Mode at 50% health
if (object_index == Obj_corruptGungler && !is_enraged && total_health <= 50) {
    is_enraged = true;
    image_blend = c_red;
}

if (instance_exists(obj_player)) {
	    // the player's center, same as obj_swing uses
	var px = (obj_player.bbox_left + obj_player.bbox_right) / 2;
	var py = (obj_player.bbox_top + obj_player.bbox_bottom) / 2;
	var player_distance = point_distance(x, y, px, py);

	// stop distance: stay on the edge of the player, not in the middle (computed once)
	if (keep_out < 0) {
	    keep_out = (abs(sprite_width) + (obj_player.bbox_right - obj_player.bbox_left)) / 2 * 0.7;
	}

    // Mastiff dash behavior
    if (object_index == Obj_corruptMastiff) {

        // Reduce cooldown
        if (dash_cooldown > 0) {
            dash_cooldown--;
        }

        // Continue dashing
        if (is_dashing) {
			
			if (player_distance <= keep_out){
				is_dashing = false;
				dash_cooldown = dash_cooldown_duration;
			}else{
	            x += lengthdir_x(dash_speed, dash_direction);
	            y += lengthdir_y(dash_speed, dash_direction);

	            dash_timer--;

	            if (dash_timer <= 0) {
	                is_dashing = false;
	                dash_cooldown = dash_cooldown_duration;
	            }
			}
        }

        // Start a dash when detecting the player
        else if (player_distance <= detection_radius && dash_cooldown <= 0) {

            is_chasing = true;
            is_dashing = true;

            dash_direction = point_direction(x, y, px, py);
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
	        image_angle = point_direction(x, y, px, py) - 90;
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
	    direction = point_direction(x, y, px, py);

	    var current_speed = base_speed;

	    if (object_index == Obj_corruptGungler && is_enraged) {
	        current_speed = base_speed * 1.5;
	    }

	    if (player_distance > keep_out) {
	        var chase_step = min(current_speed, player_distance - keep_out);   // never step inside the circle
	        x += lengthdir_x(chase_step, direction);
	        y += lengthdir_y(chase_step, direction);
	    }
	    else if (player_distance < keep_out) {
	        var push = min(2, keep_out - player_distance);                     // ease back out if the player walks into it
	        x -= lengthdir_x(push, direction);
	        y -= lengthdir_y(push, direction);
	    }
    }else {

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