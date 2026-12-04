if (sprite_index == -1) exit;

// Ghosts cannot keep a structure GUI open
if (instance_exists(obj_player) && obj_player.is_down && global.base_gui_open) {
    base_close_gui();
}

// found when you, or any teammate you can see, get close (same as the extraction zone)
if (hidden_until_found && !special_found) {
    var found = false;
    if (instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) <= reveal_range) found = true;
    for (var i = 0; i < instance_number(obj_remote_player); i++) {
        var rp = instance_find(obj_remote_player, i);
        if (point_distance(x, y, rp.x, rp.y) <= reveal_range) found = true;
    }
    if (found) {
        special_found = true;
        map_visible = true;
    }
}

// the whole drawn picture, not just the solid footprint
var sl = x - sprite_get_xoffset(sprite_index) * image_xscale;
var st = y - sprite_get_yoffset(sprite_index) * image_yscale;
var sr = sl + sprite_width;
var sb = st + sprite_height;

near_me = false;
hover_me = false;
var fade_target = 1;

if (instance_exists(obj_player)) {
    near_me = (distance_to_object(obj_player) <= interact_range);
    hover_me = point_in_rectangle(mouse_x, mouse_y, sl, st, sr, sb);

    // see-through when YOUR player stands behind it
    if (can_fade && point_distance(x, y, obj_player.x, obj_player.y) < 500) {
        var behind = (obj_player.bbox_bottom <= y)
            && rectangle_in_rectangle(obj_player.bbox_left, obj_player.bbox_top, obj_player.bbox_right, obj_player.bbox_bottom, sl, st, sr, sb) != 0;
        if (behind) fade_target = 0.45;
    }
}
fade_alpha = lerp(fade_alpha, fade_target, 0.2);

// ---- the task screen (the nine bases) ----
if (has_task && instance_exists(obj_player)) {

    // Ghosts cannot interact with structures
    if (obj_player.is_down) {
        if (global.base_gui_open && global.task_bid == base_id) {
            base_close_gui();
        }
    }
    else {
        if (global.task_bid == base_id && global.base_msg_timer > 0) {
            global.base_msg_timer--;
        }

        if (!global.base_gui_open && instance_exists(obj_player) && !obj_player.is_down) {
            // Click the base while standing close to open its screen
            if (near_me && hover_me && !global.inv_open && !global.click_used && mouse_check_button_pressed(mb_left) && !obj_player.is_down) {
                task_open(id);
                global.click_used = true;
            }
        }
        else if (global.task_bid == base_id) {
            var mx = device_mouse_x_to_gui(0);
            var my = device_mouse_y_to_gui(0);
            var clicked = mouse_check_button_pressed(mb_left);

            if (clicked) global.click_used = true;

            if (keyboard_check_pressed(vk_escape)) {
                base_close_gui();
            }
            else if (clicked) {
                var x_left = global.asm_x + global.asm_w - 38;
                var x_top = global.asm_y + 10;

                if (point_in_rectangle(mx, my, x_left, x_top, x_left + 28, x_top + 28)) {
                    base_close_gui();
                }
                else if (point_in_rectangle(mx, my, task_btn_x(), task_btn_y(), task_btn_x() + TASK_BTN_W, task_btn_y() + TASK_BTN_H)) {
                    task_lock_in();
                }
            }
        }
    }
}