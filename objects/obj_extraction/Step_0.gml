// discovered when you, or any teammate you can see, get close
if (!map_visible) {
    var found = false;
    if (instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) <= reveal_range) found = true;
    for (var i = 0; i < instance_number(obj_remote_player); i++) {
        var rp = instance_find(obj_remote_player, i);
        if (point_distance(x, y, rp.x, rp.y) <= reveal_range) found = true;
    }
    if (found) map_visible = true;
}

if (global.extract_msg_timer > 0) global.extract_msg_timer--;

if (instance_exists(obj_player)) {
    // click the zone to lock in (or to cancel)
    if (!global.inv_open && !global.base_gui_open && !global.click_used && mouse_check_button_pressed(mb_left)) {
        if (point_distance(mouse_x, mouse_y, x, y) <= EXTRACT_RADIUS) {
            global.click_used = true;
            extract_toggle(point_distance(obj_player.x, obj_player.y, x, y) <= EXTRACT_RADIUS);
        }
    }
    // a ghost can lock in from anywhere
    if (obj_player.is_down
		&& !global.inv_open
		&& !global.base_gui_open
		&& !global.click_used
		&& mouse_check_button_pressed(mb_left)
		&& point_distance(mouse_x, mouse_y, x, y) <= EXTRACT_RADIUS) {

		    global.click_used = true;
		    extract_toggle(true);
		}
}