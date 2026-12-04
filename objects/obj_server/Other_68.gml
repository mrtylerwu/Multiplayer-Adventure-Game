async_count++;                                   // debug, safe to delete
last_type = async_load[? "type"];

switch (async_load[? "type"]) {
    case network_type_connect:
	{
	    var new_socket = async_load[? "socket"];

	    ds_list_add(clients, new_socket);

	    // Sword, Axe, Pickaxe, Fishing Rod
	    player_upgrades[? new_socket] = [0, 0, 0, 0];
	}
	break;

    case network_type_disconnect:
        var dc_i = ds_list_find_index(clients, async_load[? "socket"]);
        if (dc_i != -1) ds_list_delete(clients, dc_i);
        ds_map_delete(names, async_load[? "socket"]);
        ds_map_delete(positions, async_load[? "socket"]);
        ds_map_delete(healths, async_load[? "socket"]);
        ds_map_delete(avatars, async_load[? "socket"]);
        server_broadcast_lobby();
        var dc_socket = async_load[? "socket"];
        if (ds_map_exists(player_upgrades, dc_socket)) {
            ds_map_delete(player_upgrades, dc_socket);
        }
        var dc_s = pstats[? dc_socket];
        if (!is_undefined(dc_s)) {
            if (dc_s.down) server_send_marker(dc_socket, false, 0, 0);
            ds_map_delete(pstats, dc_socket);
        }
        server_send_lock_state();
		// Cancel any fishing cast for a disconnected player
		var fish_disconnect_socket = async_load[? "socket"];

		if (ds_map_exists(fishing_casts, fish_disconnect_socket))
		{
		    ds_map_delete(fishing_casts, fish_disconnect_socket);
		}
        break;

    case network_type_data:
		var sender = async_load[? "id"];
    	if (ds_list_find_index(clients, sender) == -1) break;   // ignore data that isn't from a connected client
        packets_received++;
        var buff = async_load[? "buffer"];
        var size = async_load[? "size"];
        buffer_seek(buff, buffer_seek_start, 0);

        // one packet can hold several messages, so read until it's empty
        while (buffer_tell(buff) < size) {
            var msg_id = buffer_read(buff, buffer_u8);

            switch (msg_id) {

                case 0: // a player joined the lobby (name)
                    names[? sender] = buffer_read(buff, buffer_string);
                    server_broadcast_lobby();
                    break;

                case 1: // a player moved: remember it and tell everyone else
                    var px = buffer_read(buff, buffer_f32);
                    var py = buffer_read(buff, buffer_f32);
                    positions[? sender] = [px, py];

                    var out = buffer_create(16, buffer_grow, 1);
                    buffer_write(out, buffer_u8, 2);
                    buffer_write(out, buffer_u16, sender);
                    buffer_write(out, buffer_f32, px);
                    buffer_write(out, buffer_f32, py);
                    for (var j = 0; j < ds_list_size(clients); j++) {
                        var c = clients[| j];
                        if (c != sender) network_send_packet(c, out, buffer_tell(out));
                    }
                    buffer_delete(out);
                    break;					
				
                
				case 5: // Broadcast upgraded swing
				{
				    var swing_tool = buffer_read(buff, buffer_u8);
				    var swing_aim = buffer_read(buff, buffer_f32);
				    var swing_sweep = buffer_read(buff, buffer_s8);

				    var swing_level = 0;

				    // Get the sender's tool upgrade level
				    if (ds_map_exists(player_upgrades, sender))
				    {
				        var levels = player_upgrades[? sender];

				        if (swing_tool < array_length(levels))
				        {
				            swing_level = clamp(levels[swing_tool], 0, 5);
				        }
				    }

				    // Build packet 6 for the receiving players
				    var swb = buffer_create(16, buffer_grow, 1);

				    buffer_write(swb, buffer_u8, 6);
				    buffer_write(swb, buffer_u16, sender);
				    buffer_write(swb, buffer_u8, swing_tool);
				    buffer_write(swb, buffer_f32, swing_aim);
				    buffer_write(swb, buffer_s8, swing_sweep);

				    // NEW: include the upgrade level
				    buffer_write(swb, buffer_u8, swing_level);

				    for (var sw_i = 0; sw_i < ds_list_size(clients); sw_i++)
				    {
				        var sw_c = clients[| sw_i];

				        if (sw_c != sender)
				        {
				            network_send_packet(sw_c, swb, buffer_tell(swb));
				        }
				    }

				    buffer_delete(swb);
				}
				break;


                case 45: // a player told us what their avatar looks like: remember it and tell everyone else
                    var av_body = buffer_read(buff, buffer_u8);
                    var av_face = buffer_read(buff, buffer_u8);
                    var av_hair = buffer_read(buff, buffer_u8);
                    avatars[? sender] = [av_body, av_face, av_hair];

                    var avb = buffer_create(8, buffer_grow, 1);
                    buffer_write(avb, buffer_u8, 46);
                    buffer_write(avb, buffer_u16, sender);
                    buffer_write(avb, buffer_u8, av_body);
                    buffer_write(avb, buffer_u8, av_face);
                    buffer_write(avb, buffer_u8, av_hair);
                    for (var av_i = 0; av_i < ds_list_size(clients); av_i++) {
                        var av_c = clients[| av_i];
                        if (av_c != sender) network_send_packet(av_c, avb, buffer_tell(avb));
                    }
                    buffer_delete(avb);
                    break;

                case 7: // a player's health changed
                    var hp_new = buffer_read(buff, buffer_u16);
                    var hpm_new = buffer_read(buff, buffer_u16);
                    healths[? sender] = [hp_new, hpm_new];

                    var hrb = buffer_create(16, buffer_grow, 1);
                    buffer_write(hrb, buffer_u8, 8);
                    buffer_write(hrb, buffer_u16, sender);
                    buffer_write(hrb, buffer_u16, hp_new);
                    buffer_write(hrb, buffer_u16, hpm_new);

                    for (var hr_i = 0; hr_i < ds_list_size(clients); hr_i++) {
                        var hr_c = clients[| hr_i];
                        if (hr_c != sender) network_send_packet(hr_c, hrb, buffer_tell(hrb));
                    }
                    buffer_delete(hrb);
                    break;

                case 10: // a client is ready: send it the current world state
                    // Send all existing ground items
                    var k = ds_map_find_first(world_items);
                    while (!is_undefined(k)) {
                        var wb = buffer_create(32, buffer_grow, 1);
                        server_write_spawn(wb, k, world_items[? k]);
                        network_send_packet(sender, wb, buffer_tell(wb));
                        buffer_delete(wb);
                        k = ds_map_find_next(world_items, k);
                    }

                    // Send all existing enemies
                    var ek = ds_map_find_first(world_enemies);
                    while (!is_undefined(ek)) {
                        var eb = buffer_create(32, buffer_grow, 1);
                        server_write_enemy_spawn(eb, ek, world_enemies[? ek]);
                        network_send_packet(sender, eb, buffer_tell(eb));
                        buffer_delete(eb);
                        ek = ds_map_find_next(world_enemies, ek);
                    }

                    // Send positions of existing players
                    var pk = ds_map_find_first(positions);
                    while (!is_undefined(pk)) {
                        if (pk != sender) {
                            var ppos = positions[? pk];
                            var pb = buffer_create(16, buffer_grow, 1);
                            buffer_write(pb, buffer_u8, 2);
                            buffer_write(pb, buffer_u16, pk);
                            buffer_write(pb, buffer_f32, ppos[0]);
                            buffer_write(pb, buffer_f32, ppos[1]);
                            network_send_packet(sender, pb, buffer_tell(pb));
                            buffer_delete(pb);
                        }
                        pk = ds_map_find_next(positions, pk);
                    }

                    // Send health of existing players
                    var hk = ds_map_find_first(healths);
                    while (!is_undefined(hk)) {
                        if (hk != sender) {
                            var hv = healths[? hk];
                            var hb2 = buffer_create(16, buffer_grow, 1);
                            buffer_write(hb2, buffer_u8, 8);
                            buffer_write(hb2, buffer_u16, hk);
                            buffer_write(hb2, buffer_u16, hv[0]);
                            buffer_write(hb2, buffer_u16, hv[1]);
                            network_send_packet(sender, hb2, buffer_tell(hb2));
                            buffer_delete(hb2);
                        }
                        hk = ds_map_find_next(healths, hk);
                    }

                    // Send avatar looks of existing players
                    var ak = ds_map_find_first(avatars);
                    while (!is_undefined(ak)) {
                        if (ak != sender) {
                            var av = avatars[? ak];
                            var ab2 = buffer_create(8, buffer_grow, 1);
                            buffer_write(ab2, buffer_u8, 46);
                            buffer_write(ab2, buffer_u16, ak);
                            buffer_write(ab2, buffer_u8, av[0]);
                            buffer_write(ab2, buffer_u8, av[1]);
                            buffer_write(ab2, buffer_u8, av[2]);
                            network_send_packet(sender, ab2, buffer_tell(ab2));
                            buffer_delete(ab2);
                        }
                        ak = ds_map_find_next(avatars, ak);
                    }

                    // Send current tree and rock state
                    server_send_resource_state(sender);
				    server_send_base_state(sender);   // BASE: what's already placed
					server_send_markers(sender);          // imprints that already exist
                    break;

                case 13: // pickup request
                    var req = buffer_read(buff, buffer_u32);
                    var w = world_items[? req];

                    if (!is_undefined(w)) {
                        ds_map_delete(world_items, req);

                        // Give the item to the requester
                        var gb = buffer_create(32, buffer_grow, 1);
                        buffer_write(gb, buffer_u8, 14);
                        buffer_write(gb, buffer_string, w.item);
                        buffer_write(gb, buffer_u16, w.amount);
                        network_send_packet(sender, gb, buffer_tell(gb));
                        buffer_delete(gb);

                        // Tell everyone to remove the pickup
                        var rb = buffer_create(8, buffer_grow, 1);
                        buffer_write(rb, buffer_u8, 12);
                        buffer_write(rb, buffer_u32, req);
                        server_broadcast(rb);
                        buffer_delete(rb);
                    }
                    break;

                case 15: // drop request
                    var ditem = buffer_read(buff, buffer_string);
                    var damt = buffer_read(buff, buffer_u16);
                    var dx = buffer_read(buff, buffer_f32);
                    var dy = buffer_read(buff, buffer_f32);
                    server_spawn_item(ditem, damt, dx, dy, true);
                    break;

                case 16: // a player says they hit another player
                    var atk_victim = buffer_read(buff, buffer_u16);
                    var atk_tool = buffer_read(buff, buffer_u8);
                    var atk_dmg = tool_power(atk_tool, "player");

                    var pos_a = positions[? sender];
                    var pos_v = positions[? atk_victim];

                    // Validate the attack and distance
                    if (atk_dmg > 0 && atk_victim != sender
                        && ds_list_find_index(clients, atk_victim) != -1
                        && !is_undefined(pos_a) && !is_undefined(pos_v)
                        && point_distance(pos_a[0], pos_a[1], pos_v[0], pos_v[1]) <= 220) {

                        var dmb = buffer_create(8, buffer_grow, 1);
                        buffer_write(dmb, buffer_u8, 17);
                        buffer_write(dmb, buffer_u16, atk_dmg);
                        network_send_packet(atk_victim, dmb, buffer_tell(dmb));
                        buffer_delete(dmb);
                    }
                    break;

                case 19: // a player hit a tree or rock
				    var hr_id = buffer_read(buff, buffer_u32);
				    var hr_tool = buffer_read(buff, buffer_u8);
				    var hr_res = resources[? hr_id];
				    var hr_pos = positions[? sender];

				    if (!is_undefined(hr_res) && !is_undefined(hr_pos)) {
				        var hr_def = global.resource_db[$ hr_res.type];
				        var hr_power = tool_power(hr_tool, hr_res.type);   // 0 if this tool can't harm it
				        if (hr_power > 0 && point_distance(hr_pos[0], hr_pos[1], hr_res.x, hr_res.y) <= 260) {
				            hr_res.hp -= hr_power;
				            var hr_b = buffer_create(16, buffer_grow, 1); 
				            if (hr_res.hp > 0) {
				                buffer_write(hr_b, buffer_u8, 20);              // new health, for everyone
				                buffer_write(hr_b, buffer_u32, hr_id);
				                buffer_write(hr_b, buffer_f32, hr_res.hp);
				            } else {
				                buffer_write(hr_b, buffer_u8, 21);              // gone, for everyone
				                buffer_write(hr_b, buffer_u32, hr_id);
				                ds_map_delete(resources, hr_id);
				                ds_list_add(res_gone, hr_id);

				                // the main drop
				                var hr_amt = irandom_range(hr_def.drop_min, hr_def.drop_max);
				                server_spawn_item(hr_def.drop_item, hr_amt, hr_res.x + irandom_range(-24, 24), hr_res.y + irandom_range(0, 24), true);

				                // the bonus drop, if this resource has one (only some of the time)
				                if (variable_struct_exists(hr_def, "bonus_item") && random(1) < hr_def.bonus_chance) {
				                    var hr_bonus = irandom_range(hr_def.bonus_min, hr_def.bonus_max);
				                    if (hr_bonus > 0) {
				                        server_spawn_item(hr_def.bonus_item, hr_bonus, hr_res.x + irandom_range(-24, 24), hr_res.y + irandom_range(0, 24), true);
				                    }
				                }
				            }
				            server_broadcast(hr_b);
				            buffer_delete(hr_b);
				        }
				    }
				    break;
				
				case 38: // a player hit an enemy
				    var eh_id = buffer_read(buff, buffer_u32);
				    var eh_tool = buffer_read(buff, buffer_u8);
					
				    var eh_x = buffer_read(buff, buffer_f32);
				    var eh_y = buffer_read(buff, buffer_f32);

				    var eh_enemy = world_enemies[? eh_id];
				    var eh_pos = positions[? sender];

				    if (!is_undefined(eh_enemy) && !is_undefined(eh_pos)) {
				        var eh_power = tool_power(eh_tool, "enemy");

				       if (eh_power > 0 && eh_enemy.hp > 0 &&
						    point_distance(
						        eh_pos[0],
						        eh_pos[1],
						        eh_enemy.x,
						        eh_enemy.y
						    ) <= 260) {

				            eh_enemy.hp -= eh_power;

				            var eh_b = buffer_create(16, buffer_grow, 1);

				            if (eh_enemy.hp > 0) {
				                buffer_write(eh_b, buffer_u8, 60);
				                buffer_write(eh_b, buffer_u32, eh_id);
				                buffer_write(eh_b, buffer_f32, eh_enemy.hp);
				            }
				            else {
				                buffer_write(eh_b, buffer_u8, 30);
				                buffer_write(eh_b, buffer_u32, eh_id);
				                ds_map_delete(world_enemies, eh_id);
				            }

				            server_broadcast(eh_b);
				            buffer_delete(eh_b);
				        }
				    }
				    break;
					
				case 22: // TOTEM: someone holds the complete totem, so tell everyone
				    var win_b = buffer_create(4, buffer_grow, 1);
				    buffer_write(win_b, buffer_u8, 23);
				    server_broadcast(win_b);
				    buffer_delete(win_b);
				    break;
					
				
				case 24: // BASE: a player wants to put a totem piece in an assembly slot
					var bd_slot = buffer_read(buff, buffer_u8);
					var bd_piece = buffer_read(buff, buffer_u8);
					var bd_pos = positions[? sender];

					var bd_ok = (bd_slot < 3 && bd_piece >= 1 && bd_piece <= 3
						&& base_slots[bd_slot] == 0 && !base_restored
						&& !is_undefined(bd_pos) && point_distance(bd_pos[0], bd_pos[1], base_x, base_y) <= 500);

					if (bd_ok) {
						for (var bd_i = 0; bd_i < 3; bd_i++) {
							if (base_slots[bd_i] == bd_piece) bd_ok = false;
						}
					}

					if (bd_ok) {
						base_slots[bd_slot] = bd_piece;

						// Track placed pieces for enemy difficulty progression
						base_mask |= (1 << bd_slot);

						var placed_count = 0;
						if ((base_mask & 1) != 0) placed_count++;
						if ((base_mask & 2) != 0) placed_count++;
						if ((base_mask & 4) != 0) placed_count++;

						var spawn_intervals = [5, 3, 2, 1];       // seconds between spawns
						var spawn_caps      = [150, 175, 200, 250]; // max enemies alive

						max_enemies = spawn_caps[placed_count];
						enemy_spawn_interval = spawn_intervals[placed_count] * room_speed;

						server_send_base_state();
					} else {
						var bd_b = buffer_create(4, buffer_grow, 1);
						buffer_write(bd_b, buffer_u8, 25);
						buffer_write(bd_b, buffer_u8, bd_piece);
						network_send_packet(sender, bd_b, buffer_tell(bd_b));
						buffer_delete(bd_b);
						server_send_base_state(sender);
					}
					break;

				case 27: // BASE: a player pressed Assemble
				    var as_pos = positions[? sender];
				    var as_have = [false, false, false, false];
				    for (var as_i = 0; as_i < 3; as_i++) {
				        if (base_slots[as_i] >= 1 && base_slots[as_i] <= 3) as_have[base_slots[as_i]] = true;
				    }
				    if (!base_restored && as_have[1] && as_have[2] && as_have[3]
				        && !is_undefined(as_pos) && point_distance(as_pos[0], as_pos[1], base_x, base_y) <= 500) {
				        base_slots = [0, 0, 0];          // the three pieces are used up
				        base_restored = true;            // the totem has been assembled
						base_mask |= 8;
				        base_output = true;              // and it's waiting in the fourth slot
				        server_send_base_state();
				    }
				    break;
					
				case 28: // BASE: a player takes the finished totem
				    var tk_pos = positions[? sender];
				    if (base_output && !is_undefined(tk_pos) && point_distance(tk_pos[0], tk_pos[1], base_x, base_y) <= 500) {
				        base_output = false;

				        var tk_b = buffer_create(4, buffer_grow, 1);   // only the player who clicked first gets it
				        buffer_write(tk_b, buffer_u8, 29);
				        network_send_packet(sender, tk_b, buffer_tell(tk_b));
				        buffer_delete(tk_b);

				        server_send_base_state();                      // the fourth slot empties for everyone
				    }
				    break;
					
					
				case 40: // BASE TASK: a player opened a base screen
				    var ob_id = buffer_read(buff, buffer_u8);					
				    if (!is_undefined(base_tasks[? ob_id])) {
						
						server_send_base_task(ob_id, sender);
					}
				    break;

				case 32: // BASE TASK: a player puts items into the chest
				    var cp_id = buffer_read(buff, buffer_u8);
				    var cp_slot = buffer_read(buff, buffer_u8);
				    var cp_item = buffer_read(buff, buffer_string);
				    var cp_amt = buffer_read(buff, buffer_u16);
				    var cp_t = base_tasks[? cp_id];
				    var cp_pos = positions[? sender];
				    var cp_taken = 0;

				    if (!is_undefined(cp_t) && !is_undefined(cp_pos) && cp_slot < CHEST_SLOTS
				        && variable_struct_exists(global.item_db, cp_item)
				        && point_distance(cp_pos[0], cp_pos[1], cp_t.x, cp_t.y) <= 600) {
				        server_ensure_chest(cp_t);
				        var cp_max = global.item_db[$ cp_item].max_stack;
				        var cp_cur = cp_t.chest[cp_slot];
				        if (!is_struct(cp_cur)) {
				            cp_taken = min(cp_amt, cp_max);
				            cp_t.chest[cp_slot] = { item: cp_item, count: cp_taken };
				        } else if (cp_cur.item == cp_item) {
				            cp_taken = min(cp_amt, cp_max - cp_cur.count);
				            cp_cur.count += cp_taken;
				        }
				    }

				    if (cp_taken < cp_amt) server_send_items(sender, cp_item, cp_amt - cp_taken, 0);   // what didn't fit goes back to the player
				    if (cp_taken > 0) server_send_base_task(cp_id);                                    // everyone sees the new contents
				    break;

				case 33: // BASE TASK: a player takes items out of the chest
				    var ct_id = buffer_read(buff, buffer_u8);
				    var ct_slot = buffer_read(buff, buffer_u8);
				    var ct_one = buffer_read(buff, buffer_u8);
				    var ct_t = base_tasks[? ct_id];
				    var ct_pos = positions[? sender];

				    if (!is_undefined(ct_t) && !is_undefined(ct_pos) && ct_slot < CHEST_SLOTS
				        && point_distance(ct_pos[0], ct_pos[1], ct_t.x, ct_t.y) <= 600) {
				        server_ensure_chest(ct_t);
				        var ct_cur = ct_t.chest[ct_slot];
				        if (is_struct(ct_cur)) {
				            var ct_n = (ct_one == 1) ? 1 : ct_cur.count;
				            ct_n = min(ct_n, global.item_db[$ ct_cur.item].max_stack);   // never more than one stack at a time
				            var ct_item = ct_cur.item;
				            ct_cur.count -= ct_n;
				            if (ct_cur.count <= 0) ct_t.chest[ct_slot] = -1;
				            server_send_items(sender, ct_item, ct_n, 1);                  // onto their cursor
				            server_send_base_task(ct_id);
				        }
				    }
				    break;

				case 35: // BASE TASK: a player locks in what they staged
				    var lk_id = buffer_read(buff, buffer_u8);
				    var lk_rows = buffer_read(buff, buffer_u8);
				    var lk_t = base_tasks[? lk_id];
				    var lk_pos = positions[? sender];
				    var lk_ok = (!is_undefined(lk_t) && !is_undefined(lk_pos) && !lk_t.done
				        && lk_rows == array_length(lk_t.needs)
				        && point_distance(lk_pos[0], lk_pos[1], lk_t.x, lk_t.y) <= 600);

				    for (var lk_i = 0; lk_i < lk_rows; lk_i++) {
				        var lk_amt = buffer_read(buff, buffer_u16);      // always read, so the rest of the packet stays in step
				        if (lk_amt <= 0) continue;
				        if (lk_ok) {
				            var lk_need = lk_t.needs[lk_i];
				            var lk_take = min(lk_amt, max(0, lk_need.need - lk_need.have));
				            lk_need.have += lk_take;
				            if (lk_take > 0) {
				                // remember who put materials into this base (the Contribution stat)
				                if (!variable_struct_exists(lk_t, "contributors")) lk_t.contributors = [];
				                if (!server_array_has(lk_t.contributors, sender)) array_push(lk_t.contributors, sender);
				            }
				            if (lk_amt > lk_take) server_send_items(sender, lk_need.item, lk_amt - lk_take, 0);   // the extra goes back
				        } else if (!is_undefined(lk_t) && lk_i < array_length(lk_t.needs)) {
				            server_send_items(sender, lk_t.needs[lk_i].item, lk_amt, 0);                          // base complete or too far: all of it goes back
				        }
				    }

				    if (lk_ok) {
				        var lk_all = true;
				        for (var lk_j = 0; lk_j < array_length(lk_t.needs); lk_j++) {
				            if (lk_t.needs[lk_j].have < lk_t.needs[lk_j].need) lk_all = false;
				        }
				        if (lk_all) {
				            lk_t.done = true;
				            server_send_base_done(lk_id);      // the minimap updates for everyone
				        }
				        server_send_base_task(lk_id);
				    }
				    break;
					
				case 37: // BASE TASK: a player takes the reward from an objective base
				    var rw_id = buffer_read(buff, buffer_u8);
				    var rw_t = base_tasks[? rw_id];
				    var rw_pos = positions[? sender];
				    if (!is_undefined(rw_t) && !is_undefined(rw_pos) && rw_t.special && rw_t.done && !rw_t.reward_taken
				        && point_distance(rw_pos[0], rw_pos[1], rw_t.x, rw_t.y) <= 600) {
				        rw_t.reward_taken = true;                                              // the first one to ask gets it
				        server_stats(sender).pieces++;                                         // the Totem Pieces stat
				        server_send_items(sender, base_reward_item(rw_t.kind), 1, 1);          // onto their cursor
				        server_send_base_task(rw_id);                                          // the slot empties for everyone
				    }
				    break;
				
				case 70: // Receive tool upgrade
				{
				    var upgrade_tool = buffer_read(buff, buffer_u8);
				    var upgrade_level = buffer_read(buff, buffer_u8);

				    if (ds_map_exists(player_upgrades, sender))
				    {
				        var levels = player_upgrades[? sender];

				        if (upgrade_tool < array_length(levels))
				        {
				            var old_level = levels[upgrade_tool];

				            if (upgrade_level == old_level + 1 &&
				                upgrade_level <= 5)
				            {
				                levels[upgrade_tool] = upgrade_level;
				                player_upgrades[? sender] = levels;

				                show_debug_message(
				                    "SERVER UPGRADE | Player: " +
				                    string(sender) +
				                    " Tool: " + string(upgrade_tool) +
				                    " Level: " + string(upgrade_level)
				                );
				            }
				        }
				    }
				}
				break;

					
				case 74: // EXTRACTION: a player locks in or out
				    var lg_want = buffer_read(buff, buffer_u8);
				    var lg_totem = buffer_read(buff, buffer_u8);
				    var lg_pos = positions[? sender];
				    var lg_st = server_stats(sender);
				    var lg_far = false;
				    // a living player has to be inside the zone to lock in. a downed player (a ghost) can do it from anywhere
				    if (lg_want == 1 && !lg_st.down) {
				        lg_far = (is_undefined(lg_pos) || point_distance(lg_pos[0], lg_pos[1], extract_x, extract_y) > EXTRACT_RADIUS + 40);
				    }
				    if (!lg_far) {
				        lg_st.locked = (lg_want == 1);
				        lg_st.has_totem = lg_st.locked && (lg_totem == 1);
				    }
				    var lg_b = buffer_create(4, buffer_grow, 1);          // tell the player how it went
				    buffer_write(lg_b, buffer_u8, 39);
				    buffer_write(lg_b, buffer_u8, lg_st.locked ? 1 : 0);
				    buffer_write(lg_b, buffer_u8, lg_far ? 1 : 0);
				    network_send_packet(sender, lg_b, buffer_tell(lg_b));
				    buffer_delete(lg_b);
				    server_send_lock_state();                              // and everyone who is locked in
				    break;

				case 41: // A player went down
				    var dn_state = buffer_read(buff, buffer_u8);
				    var dn_x = buffer_read(buff, buffer_f32);
				    var dn_y = buffer_read(buff, buffer_f32);

				    var dn_st = server_stats(sender);

				    // Clients can report going DOWN, but cannot report revival.
				    if (dn_state == 1 && !dn_st.down && !game_won && !game_lost) {

				        dn_st.down = true;
				        dn_st.deaths++;
				        dn_st.mx = dn_x;
				        dn_st.my = dn_y;
				        dn_st.revive_progress = 0;

				        server_send_marker(sender, true, dn_x, dn_y);
				    }
				    break;

				case 42: // STATS: a player helped revive someone
				    server_stats(sender).revives++;
				    break;
				
				// =====================================
				// PACKET 80 - FISHING CAST REQUEST
				// =====================================

				case 80:
				{
				    // Coordinates are two f32 values = 8 bytes
				    if (size - buffer_tell(buff) < 8)
				    {
				        buffer_seek(buff, buffer_seek_start, size);
				        break;
				    }

				    var fish_x = buffer_read(buff, buffer_f32);
				    var fish_y = buffer_read(buff, buffer_f32);

				    var fish_pos = positions[? sender];

				    var fish_valid = (
				        room == rm_game &&
				        !game_won &&
				        !game_lost &&
				        !is_undefined(fish_pos) &&
				        !ds_map_exists(fishing_casts, sender)
				    );

				    if (fish_valid)
				    {
				        fish_valid = (
				            fish_x >= 0 &&
				            fish_y >= 0 &&
				            fish_x < room_width &&
				            fish_y < room_height
				        );
				    }

				    if (fish_valid)
				    {
				        fish_valid = (
				            point_distance(
				                fish_pos[0],
				                fish_pos[1],
				                fish_x,
				                fish_y
				            ) <= fishing_max_range
				        );
				    }

				    if (fish_valid)
				    {
				        // The target must be water
				        fish_valid = !world_land_at_px(fish_x, fish_y);
				    }

				    if (fish_valid)
				    {
				        // Read the server's fishing rod upgrade level
				        var fish_level = 0;

				        if (ds_map_exists(player_upgrades, sender))
				        {
				            var fish_levels = player_upgrades[? sender];

				            if (array_length(fish_levels) > 3)
				            {
				                fish_level = clamp(fish_levels[3], 0, 5);
				            }
				        }

				        // Save the active cast
				        fishing_casts[? sender] = {
				            x: fish_x,
				            y: fish_y,
				            frames: fishing_wait_frames,
				            level: fish_level
				        };

				        // Packet 82 confirms the cast was accepted
				        var ack = buffer_create(16, buffer_grow, 1);

				        buffer_write(ack, buffer_u8, 82);
				        buffer_write(ack, buffer_f32, fish_x);
				        buffer_write(ack, buffer_f32, fish_y);

				        network_send_packet(sender, ack, buffer_tell(ack));
				        buffer_delete(ack);
				    }
				    else
				    {
				        // Packet 81 with status 0 = rejected cast
				        var reject = buffer_create(8, buffer_grow, 1);

				        buffer_write(reject, buffer_u8, 81);
				        buffer_write(reject, buffer_u8, 0);

				        network_send_packet(
				            sender, reject, buffer_tell(reject)
				        );

				        buffer_delete(reject);
				    }
				}
				break;


				default: // unknown message: skip the rest of this packet
                    buffer_seek(buff, buffer_seek_start, size);
                    break;

            }
        }
        break;
}