// Draw GUI
draw_set_color(c_white);
draw_text(20, 350, "LOBBY");
draw_text(20, 400, "F1 = host   F2 = join   Enter = start (host only)   Tab = switch box");

if (!instance_exists(obj_client)) {
    var blink = ((current_time div 500) mod 2 == 0) ? "|" : "";

    draw_set_color(field == 0 ? c_yellow : c_white);
    draw_text(20, 420, "Your name");
    draw_rectangle(20, 442, 320, 472, true);
    draw_text(28, 449, name_text + (field == 0 ? blink : ""));

    draw_set_color(field == 1 ? c_yellow : c_white);
    draw_text(20, 490, "Host IP to join");
    draw_rectangle(20, 540, 320, 570, true);
    draw_text(28, 547, ip_text + (field == 1 ? blink : ""));

    draw_set_color(c_white);
} else {
    var st = obj_client.connected;
    var txt = "connecting...";
    if (st == 1) txt = "connected";
    if (st == 0) txt = "connection failed";
    draw_text(20, 280, "Status: " + txt);
    draw_text(20, 310, "Players:");
    for (var i = 0; i < array_length(obj_client.lobby); i++) {
        draw_text(40, 150 + i * 24, obj_client.lobby[i].name);
    }
}
draw_set_color(c_white);
draw_text(750, 300, "Character preview  [F3 to change color]");

var px = 850;
var py = 445;
var sc = 2.5;
var panel_half = (64*sc)/2+14;
// Backdrop behind the character preview
draw_set_color(make_color_rgb(82, 99, 122));
draw_rectangle(px - panel_half, py - panel_half, px + panel_half, py + panel_half, false);

// Reset the draw color for the rest of the lobby UI
draw_set_color(c_white);

var face_frame = 0; // Happy
var hair_frame = 1; // Bangs

// Body first, tinted
draw_sprite_ext(spr_avatarBody, global.avatar_color_id,
    px, py, sc, sc, 0, c_white, 1);

// Face and hair on top. c_white leaves their original colors unchanged.
draw_sprite_ext(spr_avatarFace, global.avatar_face_id,
    px, py, sc, sc, 0, c_white, 1);

draw_sprite_ext(spr_avatarHair, global.avatar_hair_id,
    px, py, sc, sc, 0, c_white, 1);

draw_set_color(c_white);
draw_text(750, 570, "F4: Change Face   |   F5: Change Hair");

resources_init();

/////////////////////////////////////////////////
// HOW TO PLAY BUTTON IN LOBBY
/////////////////////////////////////////////////

if (!instructions_open)
{
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();

    // Button position and size
    var bx = 25;
    var by = gh - 75;
    var bw = 200;
    var bh = 48;

    var mx = device_mouse_x_to_gui(0);
    var my = device_mouse_y_to_gui(0);

    // Hover detection
    var hovering = point_in_rectangle(
        mx, my,
        bx, by,
        bx + bw, by + bh
    );

    // Background color
    if (hovering)
    {
        draw_set_color(make_color_rgb(57, 148, 185));
    }
    else
    {
        draw_set_color(make_color_rgb(29, 85, 119));
    }

    draw_rectangle(
        bx, by,
        bx + bw, by + bh,
        false
    );

    // Button border
    draw_set_color(c_white);

    draw_rectangle(
        bx, by,
        bx + bw, by + bh,
        true
    );

    // Button text
    draw_set_font(-1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_text(
        bx + bw / 2,
        by + bh / 2,
        "HOW TO PLAY"
    );

    // Restore drawing settings
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

/////////////////////////////////////////////////
// HOW TO PLAY SCREEN
/////////////////////////////////////////////////

if (instructions_open)
{
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();

    draw_set_font(-1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    // =====================================
    // BACKGROUND
    // =====================================

    draw_set_color(make_color_rgb(16, 23, 35));
    draw_rectangle(0, 0, gw, gh, false);

    // =====================================
    // MAIN TITLE
    // =====================================

    draw_set_color(c_aqua);

    draw_text_transformed(
        30, 30,
        "HOW TO PLAY",
        2, 2, 0
    );

    // =====================================
    // BACK TO LOBBY BUTTON
    // =====================================

    var back_x = gw - 190;
    var back_y = 25;
    var back_w = 160;
    var back_h = 42;

    var mx = device_mouse_x_to_gui(0);
    var my = device_mouse_y_to_gui(0);

    var back_hover = point_in_rectangle(
        mx, my,
        back_x, back_y,
        back_x + back_w, back_y + back_h
    );

    if (back_hover)
    {
        draw_set_color(make_color_rgb(65, 143, 174));
    }
    else
    {
        draw_set_color(make_color_rgb(29, 85, 119));
    }

    draw_rectangle(
        back_x, back_y,
        back_x + back_w, back_y + back_h,
        false
    );

    draw_set_color(c_white);

    draw_rectangle(
        back_x, back_y,
        back_x + back_w, back_y + back_h,
        true
    );

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_text(
        back_x + back_w / 2,
        back_y + back_h / 2,
        "BACK TO LOBBY"
    );

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    // =====================================
    // STORY
    // =====================================

    draw_set_color(c_yellow);
    draw_text(30, 115, "THE STORY");

    draw_set_color(c_white);

    draw_text_ext(
        30, 145,
        "Your crew has arrived to cleanse the curse of this island. " +
        "Collect resources, defend yourselves against " +
        "corrupted creatures, and complete objectives " +
        "to restore the ancient totem and vanquish the curse. Work together " +
        "and escape the island!",
        24,
        max(180, gw - 440)
    );

    // =====================================
    // CONTROLS
    // =====================================

    draw_set_color(c_aqua);
    draw_text(30, 290, "CONTROLS");

    draw_set_color(c_white);

    draw_text(30, 325, "WASD - Move");
    draw_text(30, 355, "SHIFT - Sprint");
    draw_text(30, 385, "MOUSE - Aim");
    draw_text(30, 415, "LEFT CLICK - Use Tool");
    draw_text(30, 445, "1-4 - Select Tools");
    draw_text(30, 475, "E - Inventory");
    draw_text(30, 505, "TAB - Upgrade Menu");

    // =====================================
    // OBJECTIVE
    // =====================================

    draw_set_color(c_yellow);
    draw_text(30, 570, "YOUR OBJECTIVE");

    draw_set_color(c_white);

    draw_text_ext(
        30, 605,
        "Gather resources, upgrade tools, complete " +
        "base objectives, assemble the totem, " +
        "and survive until extraction.",
        24,
        max(180, gw - 440)
    );

    // =====================================
    // PRACTICE AREA
    // =====================================

    var bx = gw - 365;
    var by = gh - 290;
    var bw = 330;
    var bh = 230;

    draw_set_color(c_aqua);
    draw_text(bx, by - 30, "PRACTICE AREA");

    // Grass
    draw_set_color(make_color_rgb(59, 119, 66));

    draw_rectangle(
        bx, by,
        bx + bw, by + bh,
        false
    );

    // Water along the right side
    draw_set_color(make_color_rgb(32, 100, 158));

    draw_rectangle(
        bx + 250, by,
        bx + bw, by + bh,
        false
    );

    // Practice target
    
	// =====================================
	// PRACTICE TARGETS
	// =====================================

	// Aphid position
	var aphid_x = bx + 175;
	var aphid_y = by + 65;

	// Tree position
	var tree_x = bx + 230;
	var tree_y = by + 215;

	// ----------------------
	// DRAW APHID
	// ----------------------

	if (practice_aphid_respawn <= 0)
	{
	    var aphid_color = c_white;

	    if (practice_aphid_hit > 0)
	    {
	        aphid_color = c_red;
	    }

	    draw_sprite_ext(
	        Sprite4,
	        0,
	        aphid_x, aphid_y,
	        0.7, 0.7,
	        0,
	        aphid_color,
	        1
	    );

	    // Health bar
	    draw_set_color(c_black);
	    draw_rectangle(
	        aphid_x - 22, aphid_y - 35,
	        aphid_x + 22, aphid_y - 29,
	        false
	    );

	    draw_set_color(c_lime);
	    draw_rectangle(
	        aphid_x - 22, aphid_y - 35,
	        aphid_x - 22 + 44 *
	            (practice_aphid_hp / 3),
	        aphid_y - 29,
	        false
	    );
	}

	// ----------------------
	// DRAW TREE
	// ----------------------

	if (practice_tree_respawn <= 0)
	{
	    var tree_offset = 0;

	    if (practice_tree_hit > 0)
	    {
	        tree_offset =
	            sin(practice_tree_hit * 2) * 3;
	    }

	    draw_sprite_ext(
	        spr_tree,
	        0,
	        tree_x + tree_offset,
	        tree_y,
	        0.65, 0.65,
	        0,
	        c_white,
	        1
	    );

	    // Tree health
	    draw_set_color(c_black);
	    draw_rectangle(
	        tree_x - 22, tree_y - 95,
	        tree_x + 22, tree_y - 89,
	        false
	    );

	    draw_set_color(c_lime);
	    draw_rectangle(
	        tree_x - 22, tree_y - 95,
	        tree_x - 22 + 44 *
	            (practice_tree_hp / 3),
	        tree_y - 89,
	        false
	    );
	}

	draw_set_color(c_white);


    // =====================================
    // PRACTICE PLAYER
    // =====================================

    var cx = bx + practice_x;
    var cy = by + practice_y;

    // Body
    draw_sprite_ext(
        spr_avatarBody,
        global.avatar_color_id,
        cx, cy,
        0.75, 0.75,
        0, c_white, 1
    );

    // Face
    draw_sprite_ext(
        spr_avatarFace,
        global.avatar_face_id,
        cx, cy,
        0.75, 0.75,
        0, c_white, 1
    );

    // Hair
    draw_sprite_ext(
        spr_avatarHair,
        global.avatar_hair_id,
        cx, cy,
        0.75, 0.75,
        0, c_white, 1
    );

    // =====================================
    // PRACTICE SWING
    // =====================================

    
	// =====================================
	// PRACTICE SWORD / PICKAXE
	// =====================================

	// Select which sprite to draw
	var weapon_sprite = spr_sword;

	if (practice_tool == 1)
	{
	    weapon_sprite = spr_pickaxe;
	}

	// Aim at cursor
	var weapon_angle = practice_aim - 90;

	// Play swing animation when attacking
	if (practice_swing_timer > 0)
	{
	    var progress = 1 -
	        practice_swing_timer /
	        practice_swing_duration;

	    weapon_angle =
	        practice_aim - 145 +
	        progress * 110;
	}

	// Draw currently equipped tool
	draw_sprite_ext(
	    weapon_sprite,
	    0,
	    cx, cy,
	    0.65, 0.65,
	    weapon_angle,
	    c_white,
	    1
	);


    // =====================================
    // BORDER AND LABELS
    // =====================================

    draw_set_color(c_white);

    draw_rectangle(
        bx, by,
        bx + bw, by + bh,
        true
    );

    // Practice instructions
	draw_set_color(c_white);

	draw_text(
	    bx,
	    by + bh + 8,
	    "1: SWORD   2: PICKAXE"
	);

	// Current equipped tool
	var selected_name = "SWORD";

	if (practice_tool == 1)
	{
	    selected_name = "PICKAXE";
	}

	draw_set_color(c_yellow);

	draw_text(
	    bx,
	    by - 52,
	    "EQUIPPED: " + selected_name
	);

	draw_set_color(c_white);

    // Restore drawing settings
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
