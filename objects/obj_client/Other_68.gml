async_count++;                                   // debug, safe to delete
last_type = async_load[? "type"];

switch (async_load[? "type"]) {
    case network_type_non_blocking_connect:
        connected = async_load[? "succeeded"];
        if (connected) {
            var jb = buffer_create(32, buffer_grow, 1);
            buffer_write(jb, buffer_u8, 0);                         // 0 = join, with your name
            buffer_write(jb, buffer_string, global.player_name);
            network_send_packet(socket, jb, buffer_tell(jb));
            buffer_delete(jb);
        }
        break;

    case network_type_data:
        if (async_load[? "id"] != socket) break;   // ignore data that isn't from my server connection
        var buff = async_load[? "buffer"];
        var size = async_load[? "size"];
        buffer_seek(buff, buffer_seek_start, 0);

        while (buffer_tell(buff) < size) {
            var msg_id = buffer_read(buff, buffer_u8);
            last_msg = "msg " + string(msg_id);   // debug

            switch (msg_id) {
				    
                case 2: // another player moved
                    var pid = buffer_read(buff, buffer_u16);
                    var px = buffer_read(buff, buffer_f32);
                    var py = buffer_read(buff, buffer_f32);

                    var pl_inst = remote_players[? pid];
                    if (is_undefined(pl_inst) || !instance_exists(pl_inst)) {
                        pl_inst = instance_create_layer(px, py, "Instances", obj_remote_player);
                        pl_inst.net_pid = pid;
                        remote_players[? pid] = pl_inst;
                        var ph = pending_hp[? pid];
                        if (!is_undefined(ph)) {
                            pl_inst.hp = ph[0];
                            pl_inst.hp_max = ph[1];
                        }
                        var pav = pending_avatar[? pid];
                        if (!is_undefined(pav)) {
                            pl_inst.avatar_body = pav[0];
                            pl_inst.avatar_face = pav[1];
                            pl_inst.avatar_hair = pav[2];
                        }
                    }
                    pl_inst.target_x = px;
                    pl_inst.target_y = py;
                    break;

                case 3: // lobby list
                    var n = buffer_read(buff, buffer_u8);
                    lobby = [];
                    repeat (n) {
                        var lid = buffer_read(buff, buffer_u16);
                        var lname = buffer_read(buff, buffer_string);
                        array_push(lobby, { id: lid, name: lname });
                    }
                    break;

                case 4: // start game
                    global.world_seed = buffer_read(buff, buffer_u32);
                    world_generate(global.world_seed);
                    room_goto(rm_game);
                    break;

                
				case 6: // Another player's upgraded swing
				{
				    var spid = buffer_read(buff, buffer_u16);
				    var stool = buffer_read(buff, buffer_u8);
				    var saim = buffer_read(buff, buffer_f32);
				    var ssweep = buffer_read(buff, buffer_s8);

				    // NEW: upgraded swing level
				    var slevel = buffer_read(buff, buffer_u8);

				    var rp = remote_players[? spid];

				    if (!is_undefined(rp) &&
				        instance_exists(rp) &&
				        stool < array_length(global.tool_list))
				    {
				        var sw = instance_create_layer(
				            rp.x, rp.y,
				            "Instances",
				            obj_swing
				        );

				        sw.owner = rp.id;
				        sw.tool = stool;
				        sw.aim = saim;
				        sw.sweep = ssweep;

				        // Pass the remote player's upgrade level
				        sw.remote_upgrade_level = clamp(slevel, 0, 5);
				    }
				}
				break;


                case 46: // another player's avatar look
                    var apid = buffer_read(buff, buffer_u16);
                    var a_body = buffer_read(buff, buffer_u8);
                    var a_face = buffer_read(buff, buffer_u8);
                    var a_hair = buffer_read(buff, buffer_u8);
                    pending_avatar[? apid] = [a_body, a_face, a_hair];   // kept so it survives room changes
                    var ainst = remote_players[? apid];
                    if (!is_undefined(ainst) && instance_exists(ainst)) {
                        ainst.avatar_body = a_body;
                        ainst.avatar_face = a_face;
                        ainst.avatar_hair = a_hair;
                    }
                    break;

                case 8: // another player's health
                    var hpid = buffer_read(buff, buffer_u16);
                    var hhp = buffer_read(buff, buffer_u16);
                    var hmax = buffer_read(buff, buffer_u16);
                    var hinst = remote_players[? hpid];
                    if (!is_undefined(hinst) && instance_exists(hinst)) {
                        hinst.hp = hhp;
                        hinst.hp_max = hmax;
                    } else {
                        pending_hp[? hpid] = [hhp, hmax];
                    }
                    break;

                case 11: // an item appeared on the ground
                    var sid = buffer_read(buff, buffer_u32);
                    var sitem = buffer_read(buff, buffer_string);
                    var samt = buffer_read(buff, buffer_u16);
                    var sx = buffer_read(buff, buffer_f32);
                    var sy = buffer_read(buff, buffer_f32);

                    if (room == rm_game && !ds_map_exists(world_pickups, sid)) {
                        var it_inst = instance_create_layer(sx, sy, "Instances", global.item_db[$ sitem].obj);
                        it_inst.net_id = sid;
                        it_inst.amount = samt;
                        world_pickups[? sid] = it_inst;
                    }
                    break;

                case 12: // an item was picked up by someone
                    var rid = buffer_read(buff, buffer_u32);
                    var rinst = world_pickups[? rid];
                    if (!is_undefined(rinst) && instance_exists(rinst)) {
                        with (rinst) instance_destroy();
                    }
                    ds_map_delete(world_pickups, rid);
                    break;

                case 14: // the server says: this pickup is yours
                    var gitem = buffer_read(buff, buffer_string);
                    var gamt = buffer_read(buff, buffer_u16);
                    var gleft = inventory_add(gitem, gamt);
                    if (gleft > 0) drop_item(gitem, gleft);
                    break;

                case 16: // an enemy appeared
                    var eid = buffer_read(buff, buffer_u32);
                    var etype = buffer_read(buff, buffer_string);
					show_debug_message("CLIENT RECEIVED ENEMY: " + etype);
                    var ex = buffer_read(buff, buffer_f32);
                    var ey = buffer_read(buff, buffer_f32);

                    if (room == rm_game && !ds_map_exists(world_enemies, eid)) {
						var enemy;

						if (etype == "aphid") {
							enemy = instance_create_layer(ex, ey, "Instances", Obj_corruptAphids);
						}
						else if (etype == "mastiff") {
							enemy = instance_create_layer(ex, ey, "Instances", Obj_corruptMastiff);
						}
						else if (etype == "gungler"){
							enemy = instance_create_layer(ex,ey, "Instances", Obj_corruptGungler);
						}

						if (instance_exists(enemy)) {
							enemy.net_id = eid;
							world_enemies[? eid] = enemy;
						}
					}
                    break;

                case 17: // you got hit by another player
				    var got_dmg = buffer_read(buff, buffer_u16);
				    with (obj_player) {
				        if (object_index == obj_player && !global.locked_in) {
				            hp -= got_dmg;
				            hurt_timer = 10;
				        }
				    }
				    break;

                case 20: // a tree or rock's health changed
                    var hp_id = buffer_read(buff, buffer_u32);
                    var hp_val = buffer_read(buff, buffer_f32);
                    var hp_node = resource_nodes[? hp_id];
                    if (!is_undefined(hp_node) && instance_exists(hp_node)) {
                        if (hp_val < hp_node.hp) hp_node.shake_timer = 10;
                        hp_node.hp = hp_val;
                    }
                    break;

                case 21: // a tree or rock was cut down
                    var gone_id = buffer_read(buff, buffer_u32);
                    var gone_node = resource_nodes[? gone_id];
                    if (!is_undefined(gone_node) && instance_exists(gone_node)) {
                        with (gone_node) instance_destroy();
                    }
                    ds_map_delete(resource_nodes, gone_id);
                    break;
				
				
				case 61: // Synchronize enemy positions

				    var sync_count = buffer_read(buff, buffer_u16);

				    for (var si = 0; si < sync_count; si++) {

				        var sync_id = buffer_read(buff, buffer_u32);
				        var sync_x = buffer_read(buff, buffer_f32);
				        var sync_y = buffer_read(buff, buffer_f32);
				        var sync_angle = buffer_read(buff, buffer_f32);
				        var sync_hp = buffer_read(buff, buffer_f32);
				        var sync_enraged = buffer_read(buff, buffer_u8);

				        var sync_enemy = world_enemies[? sync_id];

				        if (!is_undefined(sync_enemy)
				        && instance_exists(sync_enemy)) {

				            sync_enemy.target_x = sync_x;
				            sync_enemy.target_y = sync_y;
				            sync_enemy.target_angle = sync_angle;

				            sync_enemy.total_health = sync_hp;
				            sync_enemy.is_enraged = (sync_enraged == 1);
				        }
				    }

				    break;

				
				case 60: // an enemy's health changed
				    var enemy_hp_id = buffer_read(buff, buffer_u32);
				    var enemy_hp_val = buffer_read(buff, buffer_f32);

				    var enemy_inst = world_enemies[? enemy_hp_id];

				    if (!is_undefined(enemy_inst) && instance_exists(enemy_inst)) {
				        enemy_inst.total_health = enemy_hp_val;
				        enemy_inst.hurt_timer = 10;
				    }
				    break;

				case 30: // an enemy was killed
                    
                    show_debug_message("PACKET 30 RECEIVED - size: " + string(size) + ", position: " + string(buffer_tell(buff)));
				    var dead_enemy_id = buffer_read(buff, buffer_u32);

				    var dead_enemy = world_enemies[? dead_enemy_id];

				    if (!is_undefined(dead_enemy) && instance_exists(dead_enemy)) {
				        with (dead_enemy) instance_destroy();
				    }

				    ds_map_delete(world_enemies, dead_enemy_id);
				    break;
					
				case 23: // TOTEM: someone holds the complete totem, so everyone wins
				    if (room != rm_win) room_goto(rm_win);
				    break;
					
				case 25: // BASE: the server didn't accept your piece, so you get it back
				    var rj_piece = buffer_read(buff, buffer_u8);
				    var rj_left = inventory_add("totem" + string(rj_piece), 1);
				    if (rj_left > 0) drop_item("totem" + string(rj_piece), rj_left);
				    break;

				case 26: // BASE: what's in the base changed
				    var bs_a = buffer_read(buff, buffer_u8);
				    var bs_b = buffer_read(buff, buffer_u8);
				    var bs_c = buffer_read(buff, buffer_u8);
				    global.base_slots = [bs_a, bs_b, bs_c];
				    global.base_restored = (buffer_read(buff, buffer_u8) == 1);
				    global.base_output = (buffer_read(buff, buffer_u8) == 1);
				    break;
					
				case 29: // BASE: you took the finished totem. it's on your cursor now
				    var tt_taken = false;
				    if (instance_exists(obj_inventory)) {
				                if (obj_inventory.drag_from == -1 && (ITEM_CLICK_CARRY || mouse_check_button(mb_left))) {
				            obj_inventory.drag_from = -2;      // -2 = it came from the base, not from an inventory slot
				            obj_inventory.drag_item = { item: "totem", count: 1 };
				            obj_inventory.held_by_button = mouse_check_button(mb_left);   // still holding the button = a drag, otherwise it sticks to the cursor
				            tt_taken = true;
				        }
				    }
				    if (!tt_taken) {
				        var tt_left = inventory_add("totem", 1);           // your hands were full: straight into the bag
				        if (tt_left > 0) drop_item("totem", tt_left);
				    }
				    break;
					
                default:
                    buffer_seek(buff, buffer_seek_start, size);
                    break;
					
				case 31: // BASE TASK: a base's requirements, progress and chest
				    var ts_id = buffer_read(buff, buffer_u8);
				    var ts_done = (buffer_read(buff, buffer_u8) == 1);
				    var ts_taken = (buffer_read(buff, buffer_u8) == 1);
				    var ts_n = buffer_read(buff, buffer_u8);
				    var ts_rows = [];
				    for (var ts_i = 0; ts_i < ts_n; ts_i++) {
				        var ts_item = buffer_read(buff, buffer_string);
				        var ts_need = buffer_read(buff, buffer_u16);
				        var ts_have = buffer_read(buff, buffer_u16);
				        array_push(ts_rows, { item: ts_item, need: ts_need, have: ts_have });
				    }
				    var ts_chest = array_create(CHEST_SLOTS, -1);
				    for (var ts_c = 0; ts_c < CHEST_SLOTS; ts_c++) {
				        if (buffer_read(buff, buffer_u8) == 1) {
				            var ts_ci = buffer_read(buff, buffer_string);
				            var ts_cn = buffer_read(buff, buffer_u16);
				            ts_chest[ts_c] = { item: ts_ci, count: ts_cn };
				        }
				    }
				    // only the base screen that is open cares
				    if (ts_id == global.task_bid) {
				        global.task_rows = ts_rows;
				        global.task_done = ts_done;
				        global.task_reward_taken = ts_taken;
				        global.task_chest = ts_chest;
				        if (array_length(global.task_stage) != ts_n) global.task_stage = array_create(ts_n, 0);
				        global.task_loaded = true;
				    }
				    break;

				case 34: // BASE TASK: the server gives you items back (a refund, or a stack from the chest)
				    var it_kind = buffer_read(buff, buffer_u8);
				    var it_item = buffer_read(buff, buffer_string);
				    var it_amt = buffer_read(buff, buffer_u16);
				    var it_placed = false;
				    if (it_kind == 1 && instance_exists(obj_inventory) && obj_inventory.drag_from == -1 && (ITEM_CLICK_CARRY || mouse_check_button(mb_left))) {
				        // below -1 means it didn't come from an inventory slot. -100 minus the slot number remembers which chest slot
				        obj_inventory.drag_from = (global.chest_take_slot >= 0) ? -100 - global.chest_take_slot : -2;
				        obj_inventory.drag_item = { item: it_item, count: it_amt };
				        obj_inventory.held_by_button = mouse_check_button(mb_left);   // still holding the button = a drag, otherwise it sticks to the cursor
				        it_placed = true;
				    }
				    global.chest_take_slot = -1;
				    if (!it_placed) {
				        var it_left = inventory_add(it_item, it_amt);
				        if (it_left > 0) drop_item(it_item, it_left);
				    }
				    break;

				case 36: // BASE TASK: a base was completed
				    var cm_id = buffer_read(buff, buffer_u8);
				    for (var cm_i = 0; cm_i < instance_number(obj_structure); cm_i++) {
				        var cm_b = instance_find(obj_structure, cm_i);
				        if (cm_b.base_id == cm_id) {
				            cm_b.completed = true;
				            cm_b.map_visible = true;          // and it shows on everyone's map, found or not
				            cm_b.special_found = true;
				        }
				    }
				    boosts_recount();
				    break;
					
				case 39: // EXTRACTION: the server's answer to your lock-in request
				    global.locked_in = (buffer_read(buff, buffer_u8) == 1);
				    if (buffer_read(buff, buffer_u8) == 1) extract_say("Get inside the zone first.");
				    break;

				case 40: // EXTRACTION: who is locked in
				    global.lock_total = buffer_read(buff, buffer_u8);
				    var lc_n = buffer_read(buff, buffer_u8);
				    global.lock_ids = [];
				    for (var lc_k = 0; lc_k < lc_n; lc_k++) array_push(global.lock_ids, buffer_read(buff, buffer_u16));
				    break;

				case 43: // THE END: everyone locked in. the stats arrive, then everyone goes to the end screen
				    var rs_n = buffer_read(buff, buffer_u8);
				    var rs_players = [];
				    for (var rs_i = 0; rs_i < rs_n; rs_i++) {
				        var rs_name = buffer_read(buff, buffer_string);
				        var rs_contrib = buffer_read(buff, buffer_u8);
				        var rs_pieces = buffer_read(buff, buffer_u8);
				        var rs_deaths = buffer_read(buff, buffer_u8);
				        var rs_revives = buffer_read(buff, buffer_u8);
				        var rs_score = buffer_read(buff, buffer_u8);
				        array_push(rs_players, { name: rs_name, contrib: rs_contrib, pieces: rs_pieces, deaths: rs_deaths, revives: rs_revives, score: rs_score });
				    }
				    var rs_got = buffer_read(buff, buffer_u8);
				    var rs_assembled = (buffer_read(buff, buffer_u8) == 1);
				    var rs_retrieved = (buffer_read(buff, buffer_u8) == 1);
				    global.results = { players: rs_players, pieces_got: rs_got, assembled: rs_assembled, retrieved: rs_retrieved };
				    room_goto(rm_win);
				    break;
					
				case 44: // GHOST: a player's imprint appears or goes away
				    var mk_pid = buffer_read(buff, buffer_u16);
				    var mk_on = buffer_read(buff, buffer_u8);
				    var mk_x = buffer_read(buff, buffer_f32);
				    var mk_y = buffer_read(buff, buffer_f32);
				    var mk_name = buffer_read(buff, buffer_string);

				    var mk_old = corpses[? mk_pid];
				    if (!is_undefined(mk_old) && instance_exists(mk_old)) with (mk_old) instance_destroy();
				    ds_map_delete(corpses, mk_pid);

				    if (mk_on == 1 && room == rm_game) {
				        var mk_inst = instance_create_layer(mk_x, mk_y, "Instances", obj_corpse);
						mk_inst.label = mk_name;
						mk_inst.net_pid = mk_pid;
						mk_inst.revive_progress = 0;
						mk_inst.revive_helpers = 0;
						// give the corpse that player's avatar look. other players' looks arrive
						// via message 46; if we don't have one, it's our own corpse, so use our choices
						var mk_av = pending_avatar[? mk_pid];
						if (!is_undefined(mk_av)) {
						    mk_inst.avatar_body = mk_av[0];
						    mk_inst.avatar_face = mk_av[1];
						    mk_inst.avatar_hair = mk_av[2];
						} else {
						    mk_inst.avatar_body = variable_global_exists("avatar_color_id") ? global.avatar_color_id : 0;
						    mk_inst.avatar_face = variable_global_exists("avatar_face_id")  ? global.avatar_face_id  : 0;
						    mk_inst.avatar_hair = variable_global_exists("avatar_hair_id")  ? global.avatar_hair_id  : 0;
						}
						corpses[? mk_pid] = mk_inst;
				    }
				    break;
					
				case 45: // Server says you have been revived

				    with (obj_player) {
				        hp = 50; //25;
				        last_hp = -1;
				    }

				    break;


				case 75: // Someone was successfully revived
				    var revived_other = buffer_read(buff, buffer_u16);

				    // The corpse is also removed through packet 44.
				    // This packet is reserved for revival effects/statistics.
				    break;


				case 47:
				    var rp_pid = buffer_read(buff, buffer_u16);
				    var rp_progress = buffer_read(buff, buffer_f32);
				    var rp_helpers = buffer_read(buff, buffer_u8);

				    var rp_corpse = corpses[? rp_pid];

				    if (!is_undefined(rp_corpse) && instance_exists(rp_corpse)) {
				        rp_corpse.revive_progress = rp_progress;
				        rp_corpse.revive_helpers = rp_helpers;
				    }

				    break;
				
				// =====================================
				// PACKET 82 - CAST ACCEPTED
				// =====================================

				case 82:
				{
				    var ack_x = buffer_read(buff, buffer_f32);
				    var ack_y = buffer_read(buff, buffer_f32);

				    fishing_casting = true;
				    fishing_x = ack_x;
				    fishing_y = ack_y;

				    fishing_message = "Waiting for a bite...";
				    fishing_message_timer = room_speed * 3;
				}
				break;


				// =====================================
				// PACKET 81 - FISHING RESULT
				// =====================================

				case 81:
				{
				    var fish_result = buffer_read(buff, buffer_u8);

				    // Stop drawing the fishing line
				    fishing_casting = false;

				    if (fish_result == 0)
				    {
				        fishing_message = "Couldn't cast here.";
				    }
				    else if (fish_result == 1)
				    {
				        fishing_message = "Nothing caught. Try again!";
				    }
				    else if (fish_result == 2)
				    {
				        // Server tells us which item we caught
				        var caught_item = buffer_read(
				            buff,
				            buffer_string
				        );

				        if (variable_struct_exists(
				            global.item_db,
				            caught_item
				        ))
				        {
				            // Add one item to inventory
				            var leftover = inventory_add(
				                caught_item,
				                1
				            );

				            // If inventory is full, drop it nearby
				            if (leftover > 0)
				            {
				                drop_item(caught_item, leftover);
				            }

				            // Show readable item name
				            fishing_message = "Caught: " +
				                global.item_db[$ caught_item].name;

				            if (caught_item == "totem")
				            {
				                fishing_message =
				                    "JACKPOT! You fished up the COMPLETE TOTEM!";
				            }
				        }
				        else
				        {
				            fishing_message = "Unknown fishing reward!";
				            show_debug_message(
				                "Unknown item from fishing: " +
				                caught_item
				            );
				        }
				    }

				    fishing_message_timer = room_speed * 3;
				}
				break;

            }
        }
        break;
}