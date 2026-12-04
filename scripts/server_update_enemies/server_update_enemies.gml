
function server_update_enemies() {

    var eid = ds_map_find_first(world_enemies);

    while (!is_undefined(eid)) {

        var e = world_enemies[? eid];

        // Find the closest connected player
        var target_x = 0;
        var target_y = 0;
        var nearest_dist = 100000000;
        var target_found = false;

        for (var i = 0; i < ds_list_size(clients); i++) {

            var sock = clients[| i];
            var p = positions[? sock];

            if (!is_undefined(p)) {

                var ph = healths[? sock];

                if (!is_undefined(ph)) {
                    if (ph[0] <= 0) continue;
                }

                var dist = point_distance(
                    e.x, e.y, p[0], p[1]
                );

                if (dist < nearest_dist) {
                    nearest_dist = dist;
                    target_x = p[0];
                    target_y = p[1];
                    target_found = true;
                }
            }
        }

        // Gungler enrage behavior
        if (e.enemy_type == "gungler" && e.hp <= 50) {
            e.is_enraged = true;
        }

        var current_speed = e.base_speed;
        var roam_speed = 2;
        var keep_out = 24;

        if (e.is_enraged) {
            current_speed *= 1.5;
            roam_speed *= 1.5;
        }

        // Determine whether to chase
        if (!target_found) {
            e.is_chasing = false;
            e.is_dashing = false;
        }
        else {
            if (nearest_dist <= e.detection_radius) {
                e.is_chasing = true;
            }

            if (nearest_dist > e.chase_limit) {
                e.is_chasing = false;
                e.is_dashing = false;
            }
        }

        // Reduce dash cooldown
        if (e.dash_cooldown > 0) {
            e.dash_cooldown--;
        }

        // Mastiff dash initiation
        if (e.enemy_type == "mastiff"
        && target_found
        && nearest_dist <= e.detection_radius
        && nearest_dist > keep_out
        && !e.is_dashing
        && e.dash_cooldown <= 0) {

            e.is_dashing = true;
            e.dash_direction = point_direction(
                e.x, e.y, target_x, target_y
            );

            e.dash_timer = max(1, round(room_speed * 0.4));
        }

        // Dash movement
        if (e.is_dashing) {

            if (nearest_dist > keep_out) {

                e.x += lengthdir_x(
                    e.base_speed * 3, e.dash_direction
                );

                e.y += lengthdir_y(
                    e.base_speed * 3, e.dash_direction
                );

                e.angle = e.dash_direction - 90;
            }

            e.dash_timer--;

            if (e.dash_timer <= 0
            || nearest_dist <= keep_out) {

                e.is_dashing = false;
                e.dash_cooldown = room_speed * 3;
            }
        }

        // Chase movement
        else if (e.is_chasing && target_found) {

            var dir = point_direction(
                e.x, e.y, target_x, target_y
            );

            if (nearest_dist > keep_out) {

                var move_amount = min(
                    current_speed,
                    nearest_dist - keep_out
                );

                e.x += lengthdir_x(move_amount, dir);
                e.y += lengthdir_y(move_amount, dir);
            }
            else if (nearest_dist < keep_out) {

                var push_amount = min(
                    2, keep_out - nearest_dist
                );

                e.x -= lengthdir_x(push_amount, dir);
                e.y -= lengthdir_y(push_amount, dir);
            }

            e.angle = dir - 90;
        }

        // Random roaming
        else {

            e.roam_timer++;

            if (e.roam_timer >= e.roam_duration) {
                e.roam_timer = 0;
                e.roam_direction = irandom(359);
            }

            e.x += lengthdir_x(
                roam_speed, e.roam_direction
            );

            e.y += lengthdir_y(
                roam_speed, e.roam_direction
            );

            e.angle = e.roam_direction - 90;
        }

        // Save the authoritative enemy state
        world_enemies[? eid] = e;

        eid = ds_map_find_next(world_enemies, eid);
    }
}
