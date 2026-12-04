server = network_create_server(network_socket_tcp, 6510, 8);
clients = ds_list_create();
names = ds_map_create();          // socket -> player name
positions = ds_map_create();      // socket -> [x, y]
healths = ds_map_create();        // socket -> [hp, hp_max]
avatars = ds_map_create();        // socket -> [body, face, hair]
world_items = ds_map_create();    // items lying on the ground
next_item_id = 1;
resources = ds_map_create();      // trees and rocks: net_id -> { type, x, y, hp }
res_gone = ds_list_create();      // ids of trees and rocks that were cut down

// debug counters: the old debug Draw GUI reads these. safe to delete along with it
packets_received = 0;
async_count = 0;
last_type = -1;

// Enemy tracking
world_enemies = ds_map_create();
next_enemy_id = 1;

// Enemy spawning settings
max_enemies = 100;
enemy_spawn_timer = 0;
enemy_spawn_interval = 15 * room_speed;

// Totem placement tracking
base_mask = 0;
base_slots = [0, 0, 0];
base_restored = false;
base_output = false;

// Base coordinates
base_x = 0;
base_y = 0;

// Extraction tracking
extract_x = 0;
extract_y = 0;
extract_timer = 0;
game_won = false;

init_log = "server_init_world has NOT run";

// Base objectives
base_tasks = ds_map_create();

player_upgrades = ds_map_create()

// Enemy synchronization
enemy_sync_timer = 0;
enemy_sync_interval = 3;
