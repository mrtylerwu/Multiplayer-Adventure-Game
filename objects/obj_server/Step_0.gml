// Server-authoritative enemy AI

// =====================================
// SERVER - PROCESS ACTIVE FISHING CASTS
// =====================================

if (room == rm_game && !game_won && !game_lost)
{
    var fish_key = ds_map_find_first(fishing_casts);

    while (!is_undefined(fish_key))
    {
        // Save next key before potentially deleting this one
        var fish_next = ds_map_find_next(
            fishing_casts,
            fish_key
        );

        var cast = fishing_casts[? fish_key];

        // Wait for the fish to bite
        cast.frames--;

        if (cast.frames <= 0)
        {
            // Result:
            // 1 = Nothing
            // 2 = Item caught

            var result = 1;
            var reward = "";

            // =================================
            // RARE EASTER EGG
            // EXACTLY 1 IN 100,000
            // =================================

            if (irandom(99999) == 0)
            {
                result = 2;
                reward = "totem";
            }
            else
            {
                // =================================
                // NORMAL CATCH CHANCE
                // =================================

                // Level 0 = 55%
                // Level 5 = 80%
                var chance = clamp(
                    55 + cast.level * 5,
                    55,
                    80
                );

                if (random(100) < chance)
                {
                    result = 2;

                    // Relative reward weights:
                    // Fish 15, Wood 10, Stone 10,
                    // Vines 5, Ore 5, Medkit 5
                    // Total weight = 50

                    var roll = irandom(49);

                    if (roll < 15)
                    {
                        reward = "fish";
                    }
                    else if (roll < 25)
                    {
                        reward = "wood";
                    }
                    else if (roll < 35)
                    {
                        reward = "stone";
                    }
                    else if (roll < 40)
                    {
                        reward = "vines";
                    }
                    else if (roll < 45)
                    {
                        reward = "ore";
                    }
                    else
                    {
                        reward = "medkit";
                    }
                }
            }

            // =================================
            // SEND RESULT TO THE FISHING PLAYER
            // =================================

            var reply = buffer_create(
                32,
                buffer_grow,
                1
            );

            // Packet 81 = Fishing result
            buffer_write(reply, buffer_u8, 81);

            // 1 = Nothing, 2 = Item
            buffer_write(reply, buffer_u8, result);

            // Only send a string if something was caught
            if (result == 2)
            {
                buffer_write(
                    reply,
                    buffer_string,
                    reward
                );
            }

            // Only send to connected players
            if (ds_list_find_index(clients, fish_key) != -1)
            {
                network_send_packet(
                    fish_key,
                    reply,
                    buffer_tell(reply)
                );
            }

            buffer_delete(reply);

            // End this cast
            ds_map_delete(fishing_casts, fish_key);
        }

        fish_key = fish_next;
    }
}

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