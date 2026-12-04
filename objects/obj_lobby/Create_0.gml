// Create
global.player_name = "";
global.join_ip = "127.0.0.1";
name_text = "";
ip_text = "127.0.0.1";
field = 0;                  // 0 = typing the name, 1 = typing the host address
keyboard_string = name_text;
avatar_colors = [c_white, c_aqua, c_lime, c_yellow];
global.avatar_color_id = 0;
global.avatar_face_id = 0;
global.avatar_hair_id = 0;
// ===================================
// HOW TO PLAY / PRACTICE AREA
// ===================================

// Instructions menu state
instructions_open = false;

// Practice player coordinates
practice_x = 110;
practice_y = 115;

// Practice attack
practice_aim = 0;
practice_swing_timer = 0;
practice_swing_duration = 16;

// Practice target
practice_hit_timer = 0;
// Practice tool selection
// 0 = Sword, 1 = Pickaxe
practice_tool = 0;

// Practice Aphid
practice_aphid_hp = 3;
practice_aphid_hit = 0;

// Practice Tree
practice_tree_hp = 3;
practice_tree_hit = 0;

// Respawn timers
practice_aphid_respawn = 0;
practice_tree_respawn = 0;