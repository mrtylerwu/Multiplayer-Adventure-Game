// Step

/////////////////////////////////////////////////
// HOW TO PLAY - BUTTON AND PRACTICE CONTROLS
/////////////////////////////////////////////////

var gui_w = display_get_gui_width();
var gui_h = display_get_gui_height();

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

// Lobby button position
var btn_x = 25;
var btn_y = gui_h - 75;
var btn_w = 200;
var btn_h = 48;

// Back button position
var back_x = gui_w - 190;
var back_y = 25;
var back_w = 160;
var back_h = 42;

// ===================================
// MOUSE BUTTON HANDLING
// ===================================

if (mouse_check_button_pressed(mb_left))
{
    if (!instructions_open)
    {
        // Open instructions from lobby button
        if (point_in_rectangle(
            mx, my,
            btn_x, btn_y,
            btn_x + btn_w, btn_y + btn_h
        ))
        {
            instructions_open = true;
            exit;
        }
    }
    else
    {
        // Close instructions from Back button
        if (point_in_rectangle(
            mx, my,
            back_x, back_y,
            back_x + back_w, back_y + back_h
        ))
        {
            instructions_open = false;
            exit;
        }
    }
}

// ===================================
// INTERACTIVE PRACTICE AREA
// ===================================

if (instructions_open)
{
	// Practice weapon switching
	if (keyboard_check_pressed(ord("1")))
	{
	    practice_tool = 0; // Sword
	}

	if (keyboard_check_pressed(ord("2")))
	{
	    practice_tool = 1; // Pickaxe
	}
    // Practice area at bottom right
    var area_x = gui_w - 365;
    var area_y = gui_h - 290;
    var area_w = 330;
    var area_h = 230;

    // WASD movement
    var move_x =
        keyboard_check(ord("D")) -
        keyboard_check(ord("A"));

    var move_y =
        keyboard_check(ord("S")) -
        keyboard_check(ord("W"));

    // Normalize diagonal movement
    var move_len = point_distance(
        0, 0, move_x, move_y
    );

    if (move_len > 0)
    {
        move_x /= move_len;
        move_y /= move_len;
    }

    // Shift to sprint
    var move_speed = 3;

    if (keyboard_check(vk_shift))
    {
        move_speed = 5;
    }

    practice_x += move_x * move_speed;
    practice_y += move_y * move_speed;

    // Keep player within grass area
    practice_x = clamp(practice_x, 24, 215);
    practice_y = clamp(practice_y, 24, area_h - 24);

    // Aim toward mouse cursor
    var player_x = area_x + practice_x;
    var player_y = area_y + practice_y;

    practice_aim = point_direction(
        player_x, player_y, mx, my
    );

    // Practice attack: left click inside practice area
    
	// =====================================
	// PRACTICE ATTACKS AND HIT DETECTION
	// =====================================

	// Target positions relative to practice area
	var aphid_x = area_x + 175;
	var aphid_y = area_y + 65;

	var tree_x = area_x + 230;
	var tree_y = area_y + 215;

	// Attack with the selected tool
	if (mouse_check_button_pressed(mb_left))
	{
	    if (point_in_rectangle(
	        mx, my,
	        area_x, area_y,
	        area_x + area_w,
	        area_y + area_h
	    ))
	    {
	        practice_swing_timer =
	            practice_swing_duration;

	        var attack_range = 100;

	        // SWORD: attack Aphid
	        if (practice_tool == 0 &&
	            practice_aphid_respawn <= 0)
	        {
	            var distance_to_aphid = point_distance(
	                player_x, player_y,
	                aphid_x, aphid_y
	            );

	            var angle_to_aphid = point_direction(
	                player_x, player_y,
	                aphid_x, aphid_y
	            );

	            if (distance_to_aphid <= attack_range &&
	                abs(angle_difference(
	                    practice_aim,
	                    angle_to_aphid
	                )) <= 55)
	            {
	                practice_aphid_hp--;
	                practice_aphid_hit = 12;

	                if (practice_aphid_hp <= 0)
	                {
	                    practice_aphid_respawn = 90;
	                }
	            }
	        }

	        // PICKAXE: hit Tree
	        if (practice_tool == 1 &&
	            practice_tree_respawn <= 0)
	        {
	            var distance_to_tree = point_distance(
	                player_x, player_y,
	                tree_x, tree_y
	            );

	            var angle_to_tree = point_direction(
	                player_x, player_y,
	                tree_x, tree_y
	            );

	            if (distance_to_tree <= attack_range &&
	                abs(angle_difference(
	                    practice_aim,
	                    angle_to_tree
	                )) <= 55)
	            {
	                practice_tree_hp--;
	                practice_tree_hit = 12;

	                if (practice_tree_hp <= 0)
	                {
	                    practice_tree_respawn = 90;
	                }
	            }
	        }
	    }
	}


    // Decrease attack timers
    if (practice_swing_timer > 0)
    {
        practice_swing_timer--;
    }
	// Aphid hit flash
	if (practice_aphid_hit > 0)
	{
	    practice_aphid_hit--;
	}

	// Tree hit flash/shake
	if (practice_tree_hit > 0)
	{
	    practice_tree_hit--;
	}

	// Aphid respawn
	if (practice_aphid_respawn > 0)
	{
	    practice_aphid_respawn--;

	    if (practice_aphid_respawn == 0)
	    {
	        practice_aphid_hp = 3;
	    }
	}

	// Tree respawn
	if (practice_tree_respawn > 0)
	{
	    practice_tree_respawn--;

	    if (practice_tree_respawn == 0)
	    {
	        practice_tree_hp = 3;
	    }
	}

    if (practice_hit_timer > 0)
    {
        practice_hit_timer--;
    }

    // Do not run F1, F2, Enter, or other lobby input
    // while using instructions
    exit;
}

var idle = !instance_exists(obj_server) && !instance_exists(obj_client);

if (idle) {
    // Tab switches between the two boxes
    if (keyboard_check_pressed(vk_tab)) {
        if (field == 0) name_text = keyboard_string; else ip_text = keyboard_string;
        field = 1 - field;
        keyboard_string = (field == 0) ? name_text : ip_text;
    }
    // whatever is typed goes into the active box (names are capped at 12 letters)
    if (field == 0) {
        if (string_length(keyboard_string) > 12) keyboard_string = string_copy(keyboard_string, 1, 12);
        name_text = keyboard_string;
    } else {
        ip_text = keyboard_string;
    }
    global.join_ip = ip_text;
}

// F1 = host
if (keyboard_check_pressed(vk_f1) && idle) {
    global.player_name = (string_length(name_text) > 0) ? name_text : "Player" + string(irandom_range(100, 999));
    global.join_ip = "127.0.0.1";
    instance_create_layer(0, 0, "Instances", obj_server);
    alarm[0] = 30;   // the host's own client joins shortly after
}

// F2 = join
if (keyboard_check_pressed(vk_f2) && idle) {
    global.player_name = (string_length(name_text) > 0) ? name_text : "Player" + string(irandom_range(100, 999));
    instance_create_layer(0, 0, "Instances", obj_client);
}

/*// Enter = start (host only)
if (keyboard_check_pressed(vk_enter) && instance_exists(obj_server)) {
    global.world_seed = irandom(999999);
    world_generate(global.world_seed);   // 1) build the island first
    server_init_world();	// 2) then place the starting items on it
	server_init_enemies(); // 2) Spawn Enemies

    with (obj_server) {                  // 3) tell everyone to start, including the seed
        var b = buffer_create(8, buffer_grow, 1);
        buffer_write(b, buffer_u8, 4);
        buffer_write(b, buffer_u32, global.world_seed);
        for (var i = 0; i < ds_list_size(clients); i++) network_send_packet(clients[| i], b, buffer_tell(b));
        buffer_delete(b);
    }
}*/
//Temporary test key for color changing
if (keyboard_check_pressed(vk_f3)) {
    var body_count = sprite_get_number(spr_avatarBody);
    global.avatar_color_id = (global.avatar_color_id + 1) mod body_count;
}

if (keyboard_check_pressed(vk_f4)) {
    var face_count = sprite_get_number(spr_avatarFace);
    global.avatar_face_id = (global.avatar_face_id + 1) mod face_count;
}

if (keyboard_check_pressed(vk_f5)) {
    var hair_count = sprite_get_number(spr_avatarHair);
    global.avatar_hair_id = (global.avatar_hair_id + 1) mod hair_count;
}

if (keyboard_check_pressed(vk_enter) && instance_exists(obj_server)) {
    global.world_seed = new_world_seed();
    world_generate(global.world_seed);
    server_init_world();
    server_init_enemies();
    
    with (obj_server) {
        var b = buffer_create(8, buffer_grow, 1);
        buffer_write(b, buffer_u8, 4);
        buffer_write(b, buffer_u32, global.world_seed);
        for (var i = 0; i < ds_list_size(clients); i++) network_send_packet(clients[| i], b, buffer_tell(b));
        buffer_delete(b);
    }
}