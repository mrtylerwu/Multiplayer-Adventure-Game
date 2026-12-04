// End Step

// =====================================
// FISHING ROD CAST
// RIGHT CLICK WHILE ROD IS EQUIPPED
// =====================================

// Fishing Rod is tool index 3
if (global.tool_selected == 3 &&
    mouse_check_button_pressed(mb_right))
{
    if (!instance_exists(obj_client)) exit;
    if (!instance_exists(obj_player)) exit;
    if (room != rm_game) exit;

    // Prevent using the rod inside menus
    if (global.inv_open || global.base_gui_open) exit;

    if (instance_exists(obj_upgrade_menu))
    {
        if (obj_upgrade_menu.menu_open) exit;
    }

    // Cannot fish while downed or locked in
    if (obj_player.is_down || global.locked_in) exit;

    // Cannot cast again until the previous cast ends
    if (obj_client.fishing_casting) exit;

    var cast_x = mouse_x;
    var cast_y = mouse_y;

    // Distance from player to cursor
    var dist = point_distance(
        obj_player.x,
        obj_player.y,
        cast_x,
        cast_y
    );

    // Maximum cast range: 220 pixels
    if (dist > 220)
    {
        obj_client.fishing_message = "Water is too far away!";
        obj_client.fishing_message_timer = room_speed * 2;
        exit;
    }

    // Make sure target is inside the map
    if (cast_x < 0 || cast_y < 0 ||
        cast_x >= room_width ||
        cast_y >= room_height)
    {
        exit;
    }

    // Player must aim at actual water
    if (world_land_at_px(cast_x, cast_y))
    {
        obj_client.fishing_message = "Aim at the water!";
        obj_client.fishing_message_timer = room_speed * 2;
        exit;
    }

    // =====================================
    // SEND FISHING REQUEST TO SERVER
    // =====================================

    var fb = buffer_create(16, buffer_grow, 1);

    // Packet 80 = request a fishing cast
    buffer_write(fb, buffer_u8, 80);
    buffer_write(fb, buffer_f32, cast_x);
    buffer_write(fb, buffer_f32, cast_y);

    net_send_to_server(fb);
    buffer_delete(fb);

    // Show the bobber immediately
    obj_client.fishing_casting = true;
    obj_client.fishing_x = cast_x;
    obj_client.fishing_y = cast_y;

    obj_client.fishing_message = "Casting...";
    obj_client.fishing_message_timer = room_speed * 3;

    // Prevent further toolbar action this step
    exit;
}

if (global.tool_selected == -1) exit;
if (global.inv_open || global.click_used) exit;
if (!mouse_check_button_pressed(mb_left)) exit;
if (!instance_exists(obj_player) || instance_exists(my_swing)) exit;   // only your own swing blocks you

var cx = (obj_player.bbox_left + obj_player.bbox_right) / 2;
var cy = (obj_player.bbox_top + obj_player.bbox_bottom) / 2;

var s = instance_create_layer(cx, cy, "Instances", obj_swing);
s.owner = obj_player.id;
s.tool = global.tool_selected;
s.aim = point_direction(cx, cy, mouse_x, mouse_y);
s.sweep = swing_dir;
my_swing = s;
swing_dir *= -1;

// tell the server, so everyone else sees it too
var b = buffer_create(8, buffer_grow, 1);
buffer_write(b, buffer_u8, 5);
buffer_write(b, buffer_u8, s.tool);
buffer_write(b, buffer_f32, s.aim);
buffer_write(b, buffer_s8, s.sweep);
net_send_to_server(b);
buffer_delete(b);