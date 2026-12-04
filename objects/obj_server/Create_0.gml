
server = network_create_server(network_socket_tcp, 6510, 8);

clients = ds_list_create();

names = ds_map_create();
positions = ds_map_create();
healths = ds_map_create();
avatars = ds_map_create();

world_items = ds_map_create();
next_item_id = 1;

resources = ds_map_create();
res_gone = ds_list_create();

// Debug counters
packets_received = 0;
async_count = 0;
last_type = -1;

// ========================================
// ENEMY TRACKING
// ========================================

world_enemies = ds_map_create();
next_enemy_id = 1;

// Enemy spawning
max_enemies = 100;
enemy_spawn_timer = 0;
enemy_spawn_interval = 15 * room_speed;

// ========================================
// TOTEM PLACEMENT
// ========================================

base_mask = 0;
base_slots = [0, 0, 0];
base_restored = false;
base_output = false;

// ========================================
// BASE COORDINATES
// ========================================

base_x = 0;
base_y = 0;

// ========================================
// EXTRACTION
// ========================================

extract_x = 0;
extract_y = 0;
extract_timer = 0;

game_won = false;
game_lost = false;

init_log = "server_init_world has NOT run";

// ========================================
// BASE OBJECTIVES
// ========================================

base_tasks = ds_map_create();

// ========================================
// PLAYER UPGRADES
// ========================================

player_upgrades = ds_map_create();

// ========================================
// ENEMY SYNCHRONIZATION
// ========================================

enemy_sync_timer = 0;
enemy_sync_interval = 3;

// ========================================
// PLAYER STATS AND LOCK-IN
// ========================================

pstats = ds_map_create();

// ========================================
// REVIVAL SYSTEM
// ========================================

revive_range = 300;
revive_required = 20;
revive_sync_clock = 0;

// =====================================
// SERVER FISHING SYSTEM
// =====================================

// Socket -> active fishing cast
fishing_casts = ds_map_create();

// 90 game steps before the result
fishing_wait_frames = 90;

// Maximum casting distance
fishing_max_range = 220;