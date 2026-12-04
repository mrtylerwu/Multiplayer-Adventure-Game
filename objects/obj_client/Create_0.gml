// Create
socket = network_create_socket(network_socket_tcp);
connect_result = network_connect_async(socket, global.join_ip, 6510);
remote_players = ds_map_create();   // player id -> their character in this game
world_pickups = ds_map_create();    // item id -> the item object in this game
resource_nodes = ds_map_create();   // tree/rock id -> the object in this game
pending_hp = ds_map_create();       // health that arrived before that player's character existed
pending_avatar = ds_map_create();   // avatar looks that arrived before that player's character existed
lobby = [];
connected = -1;

// debug values: the old debug Draw GUI reads these. safe to delete along with it
last_msg = "none";
async_count = 0;
last_type = -1; // net_id -> the object showing it
world_enemies = ds_map_create();   // enemy_id -> the enemy instance
corpses = ds_map_create();    // player id -> their imprint in this game
// =====================================
// FISHING
// =====================================

// Is this player waiting for a catch?
fishing_casting = false;

// Where the bobber is floating
fishing_x = 0;
fishing_y = 0;

// Fishing feedback
fishing_message = "";
fishing_message_timer = 0;