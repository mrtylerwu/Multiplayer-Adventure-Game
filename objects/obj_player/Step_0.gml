if (hurt_timer > 0) hurt_timer--;

// Read input
var h = keyboard_check(ord("D")) - keyboard_check(ord("A"));
var v = keyboard_check(ord("S")) - keyboard_check(ord("W"));

// Normalize diagonal movement
var len = point_distance(0, 0, h, v);
if (len > 0) {
    h /= len;
    v /= len;
}

// ---- speed and stamina (with the secret boosts from completed bases) ----
var speed_mult = 1 + boost_speed_per_base * global.boost_total;
var recover_mult = 1 + boost_regen_per_base * global.boost_total;
var drain_mult = 1 - boost_drain_per_base * min(global.boost_standard, boost_drain_max_bases);

var moving = can_move && !global.locked_in && (h != 0 || v != 0);

if (staminaBar <= 0) exhausted = true;
if (staminaBar >= stamina_recover) exhausted = false;

var sprinting = keyboard_check(vk_shift) && moving && !exhausted;
current_speed = sprinting ? a_speed : move_speed;

var feet_x = (bbox_left + bbox_right) / 2;
in_water = !world_land_at_px(feet_x, bbox_bottom);
if (in_water) current_speed = sprinting ? water_run_speed : water_walk_speed;

current_speed *= speed_mult;          // walking, sprinting and wading all get the speed boost

if (sprinting && !is_down) staminaBar -= stamina_drain * drain_mult;
else if (moving) staminaBar += stamina_regen_moving * recover_mult;
else staminaBar += stamina_regen_idle * recover_mult;
staminaBar = clamp(staminaBar, 0, stamina_max);

// ---- movement (trees and rocks block you) ----
if (can_move == true && !global.locked_in) {
    // Horizontal movement
    if (h != 0) {
        var dx = h * current_speed;
        hit_h = instance_place(x + dx, y, all);
        if (!place_meeting(x + dx, y, obj_resource) && (hit_h == noone || !hit_h.solid) && bbox_left + dx >= 0 && bbox_right + dx < room_width) {
            x += dx;
        }
    }

    // Vertical movement
    if (v != 0) {
        var dy = v * current_speed;
        hit_v = instance_place(x, y + dy, all);
        if (!place_meeting(x, y + dy, obj_resource) && (hit_v == noone || !hit_v.solid) && bbox_top + dy >= 0 && bbox_bottom + dy < room_height) {
            y += dy;
        }
    }
}

// keep the player inside the map, with a margin before the true edge
var left_off   = x - bbox_left;
var right_off  = bbox_right - x;
var top_off    = y - bbox_top;
var bottom_off = bbox_bottom - y;
x = clamp(x, edge_margin + left_off,  room_width  - edge_margin - right_off);
y = clamp(y, edge_margin + top_off,   room_height - edge_margin - bottom_off);
//x = clamp(x, 32, 12256);
//y = clamp(y, 32, 12256);

// send position to the server (once at the start, then only when it changes)
if ((!sent_start || x != last_x || y != last_y) && instance_exists(obj_client)) {
    sent_start = true;
    var b = buffer_create(16, buffer_grow, 1);
    buffer_write(b, buffer_u8, 1);
    buffer_write(b, buffer_f32, x);
    buffer_write(b, buffer_f32, y);
    network_send_packet(obj_client.socket, b, buffer_tell(b));
    buffer_delete(b);
}

// tell the server what my avatar looks like (once, when the game starts)
if (!sent_avatar && instance_exists(obj_client)) {
    sent_avatar = true;
    var ab = buffer_create(8, buffer_grow, 1);
    buffer_write(ab, buffer_u8, 45);
    buffer_write(ab, buffer_u8, variable_global_exists("avatar_color_id") ? global.avatar_color_id : 0);
    buffer_write(ab, buffer_u8, variable_global_exists("avatar_face_id")  ? global.avatar_face_id  : 0);
    buffer_write(ab, buffer_u8, variable_global_exists("avatar_hair_id")  ? global.avatar_hair_id  : 0);
    network_send_packet(obj_client.socket, ab, buffer_tell(ab));
    buffer_delete(ab);
}

if (damage_timer > 0)
{
    damage_timer -= 1 / room_speed;
}
    last_x = x;
    last_y = y;

// ---- the secret health regeneration (4 or more ordinary bases complete) ----
var regen_every = regen_table[clamp(global.boost_standard, 0, 6)];
if (regen_every > 0 && hp > 0 && hp < hp_max) {
    regen_clock += delta_time / 1000000;            // real seconds, whatever the frame rate
    if (regen_clock >= regen_every) {
        hp += 1;
        regen_clock = 0;
    }
} else {
    regen_clock = 0;
}

// keep health in range, and tell the server whenever it changes
hp = clamp(hp, 0, hp_max);
if (hp != last_hp && instance_exists(obj_client)) {
    last_hp = hp;
    var hb = buffer_create(8, buffer_grow, 1);
    buffer_write(hb, buffer_u8, 7);
    buffer_write(hb, buffer_u16, hp);
    buffer_write(hb, buffer_u16, hp_max);
    net_send_to_server(hb);
    buffer_delete(hb);
}

// TEMPORARY test keys, delete once real damage exists: K = take 10, L = heal 10
if (keyboard_check_pressed(ord("K")) && !global.locked_in) hp -= 10;
if (keyboard_check_pressed(ord("L")) && !global.locked_in) hp += 10;

// TEMPORARY: F4 teleports you next to the extraction zone
if (keyboard_check_pressed(vk_f4) && instance_exists(obj_extraction)) {
    x = obj_extraction.x + 400;
    y = obj_extraction.y;
}

// TEMPORARY: F5 makes the server drop the three totem pieces next to you
if (keyboard_check_pressed(vk_f5) && instance_exists(obj_server)) {
    for (var tp = 1; tp <= 3; tp++) {
        server_spawn_item("totem" + string(tp), 1, x + 120 * tp, y + 120, true);
    }
}

// TEMPORARY: F6 jumps to the next objective base
if (keyboard_check_pressed(vk_f6)) {
    var specials = [];
    for (var bi = 0; bi < instance_number(obj_structure); bi++) {
        var bb = instance_find(obj_structure, bi);
        if (bb.is_special) array_push(specials, bb);
    }
    if (array_length(specials) > 0) {
        dbg_special_i = (dbg_special_i + 1) mod array_length(specials);
        x = specials[dbg_special_i].x + 500;
        y = specials[dbg_special_i].y;
    }
}

// TEMPORARY: F7 jumps to the next base of any kind
if (keyboard_check_pressed(vk_f7)) {
    if (!variable_instance_exists(id, "dbg_base_i")) dbg_base_i = -1;
    var all_bases = [];
    for (var ab = 0; ab < instance_number(obj_structure); ab++) {
        var abi = instance_find(obj_structure, ab);
        if (abi.has_task) array_push(all_bases, abi);
    }
    if (array_length(all_bases) > 0) {
        dbg_base_i = (dbg_base_i + 1) mod array_length(all_bases);
        x = all_bases[dbg_base_i].x + 500;
        y = all_bases[dbg_base_i].y;
    }
}

// TEMPORARY: F8 gives materials for testing bases
if (keyboard_check_pressed(vk_f8)) {
    var mats = ["wood", "stone", "vines", "ore"];
    for (var mi = 0; mi < 4; mi++) inventory_add(mats[mi], 20);
}

// TEMPORARY: Press F6 to receive 5 Ore
if (keyboard_check_pressed(vk_f6))
{
    inventory_add("ore", 5);

    show_debug_message("CHEAT: Added 5 Ore!");
}
// TEMPORARY: F9 fakes one more completed base to test the boosts, F10 resets them
if (keyboard_check_pressed(vk_f9)) {
    global.boost_total = min(9, global.boost_total + 1);
    global.boost_standard = min(6, global.boost_standard + 1);
}
if (keyboard_check_pressed(vk_f10)) {
    global.boost_total = 0;
    global.boost_standard = 0;
}

depth = -bbox_bottom;   // lower on screen = drawn in front, so you can stand behind a tree

// ---- down state: leave an imprint when you fall, and return to it when you're revived ----
var now_down = (hp <= 0);

if (now_down != is_down) {

    is_down = now_down;

    if (is_down) {
        death_x = x;
        death_y = y;

        // Only the initial down event is reported.
        // Revival is controlled by the server.
        var dnb = buffer_create(12, buffer_grow, 1);

        buffer_write(dnb, buffer_u8, 41);
        buffer_write(dnb, buffer_u8, 1);
        buffer_write(dnb, buffer_f32, death_x);
        buffer_write(dnb, buffer_f32, death_y);

        net_send_to_server(dnb);
        buffer_delete(dnb);

    } else {

        // The server has revived us.
        x = death_x;
        y = death_y;

        global.locked_in = false;
    }
}