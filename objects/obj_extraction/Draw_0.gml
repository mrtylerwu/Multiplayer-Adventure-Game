if (view_current == 1) {
    // minimap marker, only once discovered
    if (map_visible) {
        var mm_s = view_wport[1] / camera_get_view_width(view_camera[1]);
        draw_set_color(c_black);
        draw_circle(x, y, 5 / mm_s, false);
        draw_set_color(c_aqua);
        draw_circle(x, y, 4 / mm_s, false);
        draw_set_color(c_black);
        draw_circle(x, y, 1.5 / mm_s, false);
        draw_set_color(c_white);
    }
    exit;
}

var tint = c_white;
if (variable_global_exists("base_restored") && global.base_restored) tint = make_colour_rgb(160, 255, 180);
if (global.locked_in) tint = make_colour_rgb(255, 235, 140);
draw_sprite_ext(sprite_index, 0, x, y, zone_scale, zone_scale, 0, tint, 0.7);

var total = (global.lock_total > 0) ? global.lock_total : 1 + instance_number(obj_remote_player);
var label = "EXTRACTION   locked in " + string(array_length(global.lock_ids)) + " / " + string(total);
var inside = instance_exists(obj_player) && (point_distance(obj_player.x, obj_player.y, x, y) <= EXTRACT_RADIUS);
var label2 = "Everyone has to lock in here";
if (global.locked_in) label2 = "You are locked in. Click the zone to cancel.";
else if (instance_exists(obj_player) && obj_player.is_down) label2 = "Press Space to lock in as a ghost";
else if (inside) label2 = "Click the zone to lock in";

draw_set_halign(fa_center);
draw_set_color(c_black);
draw_text(x + 1, y - EXTRACT_RADIUS - 39, label);
draw_text(x + 1, y - EXTRACT_RADIUS - 19, label2);
draw_set_color(c_white);
draw_text(x, y - EXTRACT_RADIUS - 40, label);
draw_text(x, y - EXTRACT_RADIUS - 20, label2);
if (global.extract_msg_timer > 0) {
    draw_set_color(c_yellow);
    draw_text(x, y - EXTRACT_RADIUS - 62, global.extract_msg);
}
draw_set_halign(fa_left);
draw_set_color(c_white);