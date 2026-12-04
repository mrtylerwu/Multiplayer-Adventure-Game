// Server-authoritative enemy AI
if (room == rm_game) {

    server_update_enemies();

    enemy_sync_timer++;

    if (enemy_sync_timer >= enemy_sync_interval) {

        enemy_sync_timer = 0;

        var eb = buffer_create(1024, buffer_grow, 1);

        // Packet 61: enemy synchronization
        buffer_write(eb, buffer_u8, 61);

        buffer_write(
            eb, buffer_u16,
            ds_map_size(world_enemies)
        );

        var eid = ds_map_find_first(world_enemies);

        while (!is_undefined(eid)) {

            var e = world_enemies[? eid];

            buffer_write(eb, buffer_u32, eid);
            buffer_write(eb, buffer_f32, e.x);
            buffer_write(eb, buffer_f32, e.y);
            buffer_write(eb, buffer_f32, e.angle);
            buffer_write(eb, buffer_f32, e.hp);
            buffer_write(eb, buffer_u8, e.is_enraged);

            eid = ds_map_find_next(world_enemies, eid);
        }

        server_broadcast(eb);
        buffer_delete(eb);
    }
}

// Recurring enemy spawning
if (room == rm_game) {
    enemy_spawn_timer++;

    if (enemy_spawn_timer >= enemy_spawn_interval) {
        enemy_spawn_timer = 0;

        if (ds_map_size(world_enemies) < max_enemies) {
            var p = world_random_land_point(1);
            var enemy_type;
			var spawn_roll = irandom(99);

			if (spawn_roll <= 40) {
				enemy_type = "gungler";
			}
			else if (spawn_roll <= 89 && spawn_roll > 40) {
				enemy_type = "mastiff";
			}
			else {
				enemy_type = "aphid";
			}

            server_spawn_enemy(enemy_type, p.x, p.y, true);
        }
    }
}
// the win: the totem is restored, and every connected player is inside the extraction zone
//if (game_won || !base_restored) exit;     // the totem has to be assembled first
// the game ends when every player has locked in at the extraction zone
if (game_won) exit;

// downed players and revives run EVERY frame. they used to sit below the extraction
// throttle, so they only ran every 10th frame and reviving took ~10x longer than intended
if (room == rm_game) {
    server_check_all_down();
    server_process_revivals();
}

extract_timer++;
if (extract_timer < 10) exit;       // checks about 6 times a second
extract_timer = 0;

var need = 0;
var have = 0;
for (var i = 0; i < ds_list_size(clients); i++) {
    var st = server_stats(clients[| i]);
    if (st.down && !DOWNED_MUST_LOCK_IN) continue;      // ghosts don't get a say, if you've set it that way
    need++;
    if (st.locked) have++;
}
if (need > 0 && have == need) server_end_game();
// (server_check_all_down and server_process_revivals moved above the throttle)