// scr_bases: the starter base and the extraction zone
#macro EXTRACT_RADIUS 192 //384     // how far from the zone's center counts as "inside", in pixels

#macro ASM_SLOT 60            // size of each assembly slot, in pixels
#macro ASM_GAP 22             // space between assembly slots
#macro ASM_BTN_W 170
#macro ASM_BTN_H 40

// a fresh world seed. randomize() comes first, because a launch otherwise starts from the same random state
function new_world_seed() {
    randomize();
    return irandom_range(1, 999999);
}



// how many of an item the player is carrying
function inv_count(_item) {
    var n = 0;
    for (var i = 0; i < array_length(global.inv_slots); i++) {
        var s = global.inv_slots[i];
        if (is_struct(s) && s.item == _item) n += s.count;
    }
    return n;
}

// takes items out of the inventory
function inv_take(_item, _amount) {
    for (var i = 0; i < array_length(global.inv_slots) && _amount > 0; i++) {
        var s = global.inv_slots[i];
        if (is_struct(s) && s.item == _item) {
            var n = min(_amount, s.count);
            s.count -= n;
            _amount -= n;
            if (s.count <= 0) global.inv_slots[i] = -1;
        }
    }
}

// where things sit inside the assembly panel
function asm_slot_x(_i) { return global.asm_x + (global.asm_w - (4 * ASM_SLOT + 3 * ASM_GAP)) / 2 + _i * (ASM_SLOT + ASM_GAP); }
function asm_slot_y() { return global.asm_y + 72; }
function asm_btn_x() { return global.asm_x + (global.asm_w - ASM_BTN_W) / 2; }
function asm_btn_y() { return global.asm_y + global.asm_h - ASM_BTN_H - 22; }

// which input slot (0 to 2) is under the mouse, or -1
function base_slot_at(_mx, _my) {
    for (var i = 0; i < 3; i++) {
        var sx = asm_slot_x(i);
        var sy = asm_slot_y();
        if (point_in_rectangle(_mx, _my, sx, sy, sx + ASM_SLOT, sy + ASM_SLOT)) return i;
    }
    return -1;
}

// tries to put a carried item into an assembly slot. returns true if one piece was placed
function base_deposit(_slot, _item) {
    var piece = 0;
    if (_item == "totem1") piece = 1;
    if (_item == "totem2") piece = 2;
    if (_item == "totem3") piece = 3;

    if (global.base_restored) { base_say("The totem is already assembled."); return false; }
    if (piece == 0) { base_say("Only totem pieces fit here."); return false; }
    if (global.base_slots[_slot] != 0) { base_say("That slot is taken."); return false; }
    for (var i = 0; i < 3; i++) {
        if (global.base_slots[i] == piece) { base_say("That piece is already in the base."); return false; }
    }

    global.base_slots[_slot] = piece;       // shown right away, the server confirms (or sends the piece back)
    var b = buffer_create(4, buffer_grow, 1);
    buffer_write(b, buffer_u8, 24);
    buffer_write(b, buffer_u8, _slot);
    buffer_write(b, buffer_u8, piece);
    net_send_to_server(b);
    buffer_delete(b);
    return true;
}

// asks the server to assemble the totem
function base_request_restore() {
    var b = buffer_create(4, buffer_grow, 1);
    buffer_write(b, buffer_u8, 27);
    net_send_to_server(b);
    buffer_delete(b);
}

// the Assemble button
function base_assemble_click() {
    if (global.base_restored) { base_say("The totem is already assembled."); return; }

    var have = [false, false, false, false];
    for (var i = 0; i < 3; i++) {
        var p = global.base_slots[i];
        if (p >= 1 && p <= 3) have[p] = true;
    }

    var missing = [];
    for (var k = 1; k <= 3; k++) {
        if (!have[k]) array_push(missing, "Piece " + string(k));
    }

    if (array_length(missing) > 0) {
        var txt = "Missing: ";
        for (var m = 0; m < array_length(missing); m++) {
            txt += missing[m];
            if (m < array_length(missing) - 1) txt += ", ";
        }
        base_say(txt);
    } else {
        base_request_restore();
    }
}

// ---- where the structures go ----
// the list of structures for a seed. the server and every game run this and get the same result
function structures_generate(_seed) {
    // computed once per seed
    if (variable_global_exists("struct_cache_seed") && global.struct_cache_seed == _seed) return global.struct_cache;

    random_set_seed(_seed + 4242);
    var list = [];

    // the starter base: a few tiles north of the spawn point, so everyone sees it on arrival
    array_push(list, { type: "base_start", x: (GW div 2) * CELL + CELL / 2, y: (GH div 2 - 3) * CELL, r: 3, cx: GW div 2, cy: GH div 2 - 4 });

    // which water is the sea (connected to the map edge) and which is a pond
    var total = GW * GH;
    var land01 = array_create(total, 0);
    for (var i = 0; i < total; i++) {
        if (global.world_grid[i] >= T_SAND) land01[i] = 1;
    }
    var sea = grid_ocean(land01);

    // the extraction zone: on SAND, on the coast, out toward the edge of the island
    var ex = -1;
    var ey = -1;
    for (var tries = 0; tries < 20000 && ex < 0; tries++) {
        var relaxed = (tries >= 10000);      // rules loosen if nothing fit in the first half
        var gx = irandom_range(8, GW - 9);
        var gy = irandom_range(8, GH - 9);

        if (global.world_grid[gy * GW + gx] != T_SAND) continue;                 // sand only

        var d = point_distance(gx, gy, GW / 2, GH / 2) / (GW / 2);              // 0 = center, 1 = map edge
        if (d < (relaxed ? 0.35 : 0.55)) continue;                               // toward the outskirts

        // the sea has to be close (ponds don't count)...
        var sea_r = relaxed ? 7 : 5;
        var near_sea = false;
        for (var oy = -sea_r; oy <= sea_r && !near_sea; oy++) {
            for (var ox = -sea_r; ox <= sea_r && !near_sea; ox++) {
                if (sea[(gy + oy) * GW + gx + ox] == 1) near_sea = true;
            }
        }
        if (!near_sea) continue;

        // ...but the middle of the zone should be dry land
        var dry_r = relaxed ? 1 : 2;
        var dry = true;
        for (var oy2 = -dry_r; oy2 <= dry_r && dry; oy2++) {
            for (var ox2 = -dry_r; ox2 <= dry_r && dry; ox2++) {
                if (!world_land_at_cell(gx + ox2, gy + oy2)) dry = false;
            }
        }
        if (!dry) continue;

        ex = gx;
        ey = gy;
    }

    // last resort: the sand tile farthest from the center
    if (ex < 0) {
        var best = -1;
        for (var c = 0; c < total; c++) {
            if (global.world_grid[c] != T_SAND) continue;
            var cx = c mod GW;
            var cy = c div GW;
            var cd = point_distance(cx, cy, GW / 2, GH / 2);
            if (cd > best) {
                best = cd;
                ex = cx;
                ey = cy;
            }
        }
        if (ex < 0) {                      // no sand at all, which shouldn't happen
            ex = GW div 2;
            ey = GH div 2;
        }
    }
    array_push(list, { type: "extraction", x: ex * CELL + CELL / 2, y: ey * CELL + CELL / 2, r: 4, cx: ex, cy: ey });

    // ---- the nine bases: 3 large, 3 medium, 3 small, spread out over the island ----
    var kinds = [
        { type: "base_large",  r: 4 },
        { type: "base_medium", r: 3 },
        { type: "base_small",  r: 2 }
    ];
    var spots = [];                                   // [tile x, tile y] of everything placed so far, to keep them apart
    for (var sp = 0; sp < array_length(list); sp++) array_push(spots, [list[sp].cx, list[sp].cy]);

    var min_sep = 24;                                 // tiles between buildings. shrinks if the island is too crowded
    var first_base = array_length(list);

    for (var kd = 0; kd < 3; kd++) {
        var kind = kinds[kd];
        for (var copy = 0; copy < 3; copy++) {
            var bs_done = false;
            for (var bs_try = 0; bs_try < 15000 && !bs_done; bs_try++) {
                if (bs_try > 0 && bs_try mod 3000 == 0) min_sep = max(10, min_sep - 4);

                var bs_x = irandom_range(10, GW - 11);
                var bs_y = irandom_range(10, GH - 11);

                var bs_d = point_distance(bs_x, bs_y, GW / 2, GH / 2) / (GW / 2);
                if (bs_d < 0.2 || bs_d > 0.78) continue;             // not on top of the spawn, not out on the coast

                // the whole footprint has to be dry (grass if possible, sand once the search gets desperate)
                var bs_need = (bs_try < 9000) ? T_GRASS : T_SAND;
                var bs_ok = true;
                for (var bs_oy = -kind.r; bs_oy <= kind.r && bs_ok; bs_oy++) {
                    for (var bs_ox = -kind.r; bs_ox <= kind.r && bs_ok; bs_ox++) {
                        if (world_terrain_at_cell(bs_x + bs_ox, bs_y + bs_oy) < bs_need) bs_ok = false;
                    }
                }
                if (!bs_ok) continue;

                // far enough from everything else
                for (var bs_k = 0; bs_k < array_length(spots) && bs_ok; bs_k++) {
                    if (point_distance(bs_x, bs_y, spots[bs_k][0], spots[bs_k][1]) < min_sep) bs_ok = false;
                }
                if (!bs_ok) continue;

                array_push(list, {
                    type: kind.type,
                    x: bs_x * CELL + CELL / 2,
                    y: (bs_y + kind.r + 1) * CELL,         // the bottom edge of its footprint
                    r: kind.r,
                    cx: bs_x,
                    cy: bs_y,
                    special: false
                });
                array_push(spots, [bs_x, bs_y]);
                bs_done = true;
            }
        }
    }

    // one base of each size is the objective base
    for (var sk = 0; sk < 3; sk++) {
        var picks = [];
        for (var si2 = first_base; si2 < array_length(list); si2++) {
            if (list[si2].type == kinds[sk].type) array_push(picks, si2);
        }
        if (array_length(picks) > 0) list[picks[irandom(array_length(picks) - 1)]].special = true;
    }

    global.struct_cache_seed = _seed;
    global.struct_cache = list;
    randomize();
    return list;
}


#macro BASE_MSG_FRAMES 140    // how long popup messages stay up, in frames (60 frames = 1 second)

// a short popup message on the assembly panel
function base_say(_text) {
    global.base_msg = _text;
    global.base_msg_timer = BASE_MSG_FRAMES;
}

// press the finished totem to pick it up onto your cursor
function base_take_totem() {
    if (!global.base_output) return;
    if (instance_exists(obj_inventory) && obj_inventory.drag_from != -1) {
        base_say("Your hands are full.");
        return;
    }
    var b = buffer_create(4, buffer_grow, 1);
    buffer_write(b, buffer_u8, 28);
    net_send_to_server(b);
    buffer_delete(b);
}

// ---- server side ----
function server_register_structures() {
	server_register_bases();        // BASE TASKS
    var list = structures_generate(global.world_seed);
    with (obj_server) {
        base_slots = [0, 0, 0];
        base_restored = false;
        base_output = false;
        game_won = false;
        for (var i = 0; i < array_length(list); i++) {
            var s = list[i];
            if (s.type == "base_start") { base_x = s.x; base_y = s.y; }
            if (s.type == "extraction") { extract_x = s.x; extract_y = s.y; }
        }
    }
}

// tells everyone (or one client) what is in the base
function server_send_base_state(_socket = -1) {
    var b = buffer_create(8, buffer_grow, 1);
    buffer_write(b, buffer_u8, 26);
    for (var i = 0; i < 3; i++) buffer_write(b, buffer_u8, obj_server.base_slots[i]);
    buffer_write(b, buffer_u8, obj_server.base_restored ? 1 : 0);
    buffer_write(b, buffer_u8, obj_server.base_output ? 1 : 0);
    if (_socket == -1) server_broadcast(b);
    else network_send_packet(_socket, b, buffer_tell(b));
    buffer_delete(b);
}

// ================= base tasks and chests =================
#macro CHEST_COLS 3
#macro CHEST_ROWS 4
#macro CHEST_SLOTS 12
#macro CHEST_SLOT_PX 56
#macro CHEST_PAD 6
#macro TASK_SLOT 52          // size of a deposit slot
#macro TASK_ROW_H 66         // height of one requirement row
#macro TASK_BTN_W 180
#macro TASK_BTN_H 40


// closes the base screen and the inventory together
function base_close_gui() {
    task_return_all_staged();
    global.base_gui_open = false;
    global.inv_open = false;
    global.ui_mode = 0;
    global.task_bid = -1;
    global.left_w = 0;
    global.asm_w = 350;
    global.asm_h = 240;
    if (instance_exists(obj_player)) obj_player.can_move = true;
}

// every game builds the same structures from the world seed
function structures_spawn() {
    var list = structures_generate(global.world_seed);
    for (var i = 0; i < array_length(list); i++) {
        var s = list[i];
        var o = noone;
        var kind_name = "";
        if (s.type == "base_start") o = obj_base_start;
        else if (s.type == "extraction") o = obj_extraction;
        else if (s.type == "base_small") { o = obj_base_small; kind_name = "small"; }
        else if (s.type == "base_medium") { o = obj_base_medium; kind_name = "medium"; }
        else if (s.type == "base_large") { o = obj_base_large; kind_name = "large"; }
        if (o == noone) continue;

        var inst = instance_create_layer(s.x, s.y, "Instances", o);
        if (kind_name != "") {
            inst.hidden_until_found = true;     // not on the minimap until a player gets close
            inst.map_visible = false;
            inst.base_id = i + 1;               // the same number on the server
            inst.kind = kind_name;
        }
        if (variable_struct_exists(s, "special") && s.special) {
            inst.is_special = true;             // the objective bases get the diamond once found
        }
    }
}

// ---- what each base asks for, and what its chest might hold ----
// need: an item and a range. the amount is picked once per base when the game starts
// loot: an item, a range, and a chance (0 to 1) that the item is in the chest at all. if it is, the amount is picked from the range
function base_defs(_kind, _special) {
    var d = { need: [], loot: [] };

    if (_kind == "small" && !_special) {
        d.need = [ { item: "wood", lo: 20, hi: 25 }, { item: "stone", lo: 15, hi: 20 } ];
        d.loot = [
            { item: "vines",  lo: 0, hi: 3, chance: 0.7 },
            { item: "medkit", lo: 0, hi: 1, chance: 0.5 }
        ];
    } else if (_kind == "small") {
        d.need = [ { item: "wood", lo: 30, hi: 35 }, { item: "stone", lo: 27, hi: 33 }, { item: "vines", lo: 17, hi: 23 } ];
        d.loot = [
            { item: "vines", lo: 0, hi: 3, chance: 0.7 },
            { item: "wood",  lo: 0, hi: 5, chance: 0.7 },
            { item: "stone", lo: 0, hi: 5, chance: 0.7 }
        ];
    } else if (_kind == "medium" && !_special) {
        d.need = [ { item: "wood", lo: 30, hi: 40 }, { item: "stone", lo: 27, hi: 33 }, { item: "vines", lo: 17, hi: 23 }, { item: "ore", lo: 17, hi: 23 } ];
        d.loot = [
            { item: "ore",    lo: 0, hi: 3, chance: 0.7 },
            { item: "wood",   lo: 1, hi: 5, chance: 1.0 },
            { item: "stone",  lo: 0, hi: 5, chance: 0.7 },
            { item: "medkit", lo: 0, hi: 2, chance: 0.5 }
        ];
    } else if (_kind == "medium") {
        d.need = [ { item: "wood", lo: 35, hi: 45 }, { item: "stone", lo: 35, hi: 45 }, { item: "vines", lo: 20, hi: 30 }, { item: "ore", lo: 20, hi: 25 } ];
        d.loot = [
            { item: "vines",  lo: 0, hi: 8, chance: 0.7 },
            { item: "ore",    lo: 0, hi: 8, chance: 0.7 },
            { item: "wood",   lo: 0, hi: 5, chance: 0.7 },
            { item: "stone",  lo: 1, hi: 5, chance: 1.0 },
            { item: "medkit", lo: 0, hi: 1, chance: 0.5 }
        ];
    } else if (_kind == "large" && !_special) {
        d.need = [ { item: "wood", lo: 40, hi: 55 }, { item: "stone", lo: 35, hi: 50 }, { item: "vines", lo: 25, hi: 35 }, { item: "ore", lo: 25, hi: 35 } ];
        d.loot = [
            { item: "vines",  lo: 1, hi: 10, chance: 1.0 },
            { item: "ore",    lo: 1, hi: 10, chance: 1.0 },
            { item: "wood",   lo: 0, hi: 10, chance: 0.8 },
            { item: "stone",  lo: 3, hi: 10, chance: 1.0 },
            { item: "medkit", lo: 1, hi: 1,  chance: 1.0 }
        ];
    } else {   // large, special
        d.need = [ { item: "wood", lo: 50, hi: 65 }, { item: "stone", lo: 45, hi: 60 }, { item: "vines", lo: 30, hi: 40 }, { item: "ore", lo: 30, hi: 40 } ];
        d.loot = [
            { item: "vines",  lo: 5, hi: 10, chance: 1.0 },
            { item: "ore",    lo: 5, hi: 10, chance: 1.0 },
            { item: "wood",   lo: 3, hi: 10, chance: 1.0 },
            { item: "stone",  lo: 0, hi: 10, chance: 0.8 },
            { item: "medkit", lo: 0, hi: 2,  chance: 0.6 }
        ];
    }
    return d;
}

// ---- where things sit on the screen ----
function chest_panel_w() { return CHEST_COLS * (CHEST_SLOT_PX + CHEST_PAD) + CHEST_PAD; }
function chest_panel_h() { return CHEST_ROWS * (CHEST_SLOT_PX + CHEST_PAD) + CHEST_PAD + 30; }
function chest_slot_x(_i) { return global.left_x + CHEST_PAD + (_i mod CHEST_COLS) * (CHEST_SLOT_PX + CHEST_PAD); }
function chest_slot_y(_i) { return global.left_y + 30 + CHEST_PAD + (_i div CHEST_COLS) * (CHEST_SLOT_PX + CHEST_PAD); }

function chest_slot_at(_mx, _my) {
    if (global.left_w <= 0) return -1;
    for (var i = 0; i < CHEST_SLOTS; i++) {
        var sx = chest_slot_x(i);
        var sy = chest_slot_y(i);
        if (point_in_rectangle(_mx, _my, sx, sy, sx + CHEST_SLOT_PX, sy + CHEST_SLOT_PX)) return i;
    }
    return -1;
}

function task_slot_x() { return global.asm_x + 16; }
function task_slot_y(_row) { return global.asm_y + 50 + _row * TASK_ROW_H; }
function task_btn_x() { return global.asm_x + (global.asm_w - TASK_BTN_W) / 2; }
function task_btn_y() { return global.asm_y + global.asm_h - TASK_BTN_H - 18; }

function task_slot_at(_mx, _my) {
    for (var i = 0; i < array_length(global.task_rows); i++) {
        var sx = task_slot_x();
        var sy = task_slot_y(i);
        if (point_in_rectangle(_mx, _my, sx, sy, sx + TASK_SLOT, sy + TASK_SLOT)) return i;
    }
    return -1;
}

// how many more of a row this player could still stage
function task_row_remaining(_row) {
    var r = global.task_rows[_row];
    return max(0, r.need - r.have - global.task_stage[_row]);
}

// puts items from the carried stack into a deposit slot (staged, not locked in yet). returns how many were taken
function task_stage_add(_row, _item, _count) {
    if (!global.task_loaded) return 0;
    if (global.task_done) { base_say("This base is already complete."); return 0; }
    var r = global.task_rows[_row];
    if (_item != r.item) { base_say("This slot needs " + global.item_db[$ r.item].name + "."); return 0; }
    var can = task_row_remaining(_row);
    if (can <= 0) { base_say("That one is already covered."); return 0; }
    var n = min(_count, can);
    global.task_stage[_row] += n;
    return n;
}

// takes staged items back out of a deposit slot and into the inventory
function task_unstage(_row, _all) {
    if (!global.task_loaded) return;
    var have = global.task_stage[_row];
    if (have <= 0) return;
    var n = _all ? have : 1;
    global.task_stage[_row] -= n;
    var item = global.task_rows[_row].item;
    var left = inventory_add(item, n);
    if (left > 0) drop_item(item, left);
}

// anything still staged goes back to the inventory (when the screen closes)
function task_return_all_staged() {
    if (!global.task_loaded) return;
    for (var i = 0; i < array_length(global.task_stage) && i < array_length(global.task_rows); i++) {
        var n = global.task_stage[i];
        if (n > 0) {
            var item = global.task_rows[i].item;
            var left = inventory_add(item, n);
            if (left > 0) drop_item(item, left);
            global.task_stage[i] = 0;
        }
    }
}

// the DEPOSIT button: locks in everything staged
function task_lock_in() {
    if (!global.task_loaded) return;
    if (global.task_done) { base_say("This base is already complete."); return; }

    var total = 0;
    for (var i = 0; i < array_length(global.task_stage); i++) total += global.task_stage[i];
    if (total <= 0) { base_say("Put something in a slot first."); return; }

    var b = buffer_create(32, buffer_grow, 1);
    buffer_write(b, buffer_u8, 35);
    buffer_write(b, buffer_u8, global.task_bid);
    buffer_write(b, buffer_u8, array_length(global.task_rows));
    for (var k = 0; k < array_length(global.task_rows); k++) {
        buffer_write(b, buffer_u16, global.task_stage[k]);
        global.task_stage[k] = 0;
    }
    net_send_to_server(b);
    buffer_delete(b);
}

// ---- the chest (client side) ----
// sends items from the carried stack into a chest slot. returns how many were sent (taken off the cursor)
function chest_request_put(_slot, _item, _count) {
    if (!global.task_loaded) return 0;
    var current = global.task_chest[_slot];
    if (is_struct(current) && current.item != _item) { base_say("That slot holds something else."); return 0; }
    var max_stack = global.item_db[$ _item].max_stack;
    var space_left = is_struct(current) ? max_stack - current.count : max_stack;
    if (space_left <= 0) { base_say("That slot is full."); return 0; }
    var n = min(_count, space_left);

    var b = buffer_create(16, buffer_grow, 1);
    buffer_write(b, buffer_u8, 32);
    buffer_write(b, buffer_u8, global.task_bid);
    buffer_write(b, buffer_u8, _slot);
    buffer_write(b, buffer_string, _item);
    buffer_write(b, buffer_u16, n);
    net_send_to_server(b);
    buffer_delete(b);
    return n;
}

// asks for a stack (or just one item) out of a chest slot. it arrives on your cursor
function chest_request_take(_slot, _one) {
    if (!global.task_loaded) return;
    if (!is_struct(global.task_chest[_slot])) return;
    global.chest_take_slot = _slot;       // remembered, so the stack knows where it came from when it arrives
    var b = buffer_create(8, buffer_grow, 1);
    buffer_write(b, buffer_u8, 33);
    buffer_write(b, buffer_u8, global.task_bid);
    buffer_write(b, buffer_u8, _slot);
    buffer_write(b, buffer_u8, _one ? 1 : 0);
    net_send_to_server(b);
    buffer_delete(b);
}

// tells a newcomer which bases are already complete
function server_send_base_completions(_socket) {
    with (obj_server) {
        var k = ds_map_find_first(base_tasks);
        while (!is_undefined(k)) {
            if (base_tasks[? k].done) {
                var b = buffer_create(4, buffer_grow, 1);
                buffer_write(b, buffer_u8, 36);
                buffer_write(b, buffer_u8, k);
                network_send_packet(_socket, b, buffer_tell(b));
                buffer_delete(b);
            }
            k = ds_map_find_next(base_tasks, k);
        }
    }
}

// the chest is filled the first time somebody opens the base
function server_ensure_chest(_t) {
    if (!is_undefined(_t.chest)) return;
    var chest = array_create(CHEST_SLOTS, -1);
    var def = base_defs(_t.kind, _t.special);
    var slot = 0;
    for (var i = 0; i < array_length(def.loot); i++) {
        var e = def.loot[i];
        if (random(1) >= e.chance) continue;                      // this item isn't in this chest
        var amt = irandom_range(e.lo, e.hi);
        var max_stack = global.item_db[$ e.item].max_stack;
        while (amt > 0 && slot < CHEST_SLOTS) {
            var n = min(amt, max_stack);
            chest[slot] = { item: e.item, count: n };
            slot++;
            amt -= n;
        }
    }
    _t.chest = chest;
}

// sends items to one player. _kind: 0 = back into their inventory, 1 = onto their cursor
function server_send_items(_socket, _item, _amount, _kind) {
    var b = buffer_create(16, buffer_grow, 1);
    buffer_write(b, buffer_u8, 34);
    buffer_write(b, buffer_u8, _kind);
    buffer_write(b, buffer_string, _item);
    buffer_write(b, buffer_u16, _amount);
    network_send_packet(_socket, b, buffer_tell(b));
    buffer_delete(b);
}

// tells everyone a base is complete
function server_send_base_done(_bid) {
    var b = buffer_create(4, buffer_grow, 1);
    buffer_write(b, buffer_u8, 36);
    buffer_write(b, buffer_u8, _bid);
    server_broadcast(b);
    buffer_delete(b);
}

// ================= objective rewards and item handling =================
#macro ITEM_CLICK_CARRY true   // true: click an item and it stays on your cursor (dragging works too). false: items only move by dragging

// the totem piece each kind of objective base gives
function base_reward_item(_kind) {
    if (_kind == "small") return "totem1";
    if (_kind == "medium") return "totem2";
    return "totem3";
}

// like draw_item_icon, but with a tint (used for the greyed-out preview)
function draw_item_icon_tint(_item, _cx, _cy, _size, _alpha, _col) {
    var spr = global.item_db[$ _item].sprite;
    var sw = sprite_get_width(spr);
    var sh = sprite_get_height(spr);
    var sc = _size / max(sw, sh);
    var dx = _cx - (sw / 2 - sprite_get_xoffset(spr)) * sc;
    var dy = _cy - (sh / 2 - sprite_get_yoffset(spr)) * sc;
    draw_sprite_ext(spr, 0, dx, dy, sc, sc, 0, _col, _alpha);
}

function bases_init() {
	global.chest_take_slot = -1;       // which chest slot you last asked for a stack from
    global.boost_total = 0;            // how many bases are complete (for the secret boosts)
    global.boost_standard = 0;         // how many of those are ordinary (non-objective) bases
	
    global.base_gui_open = false;
    global.ui_mode = 0;                // 0 = no base screen, 1 = starter base, 2 = a task base

    // starter base
    global.base_slots = [0, 0, 0];
    global.base_restored = false;
    global.base_output = false;
    global.base_msg = "";
    global.base_msg_timer = 0;

    // panel positions (the inventory sets these every frame while a base screen is open)
    global.asm_x = 0;
    global.asm_y = 0;
    global.asm_w = 350;
    global.asm_h = 240;
    global.asm_gap = 20;
    global.left_x = 0;
    global.left_y = 0;
    global.left_w = 0;                 // 0 = no left panel
    global.left_h = 0;

    // task bases
    global.task_bid = -1;              // which base's screen is open
    global.task_special = false;       // is it an objective base (it has a reward slot)
    global.task_loaded = false;
    global.task_done = false;
    global.task_reward_taken = false;
    global.task_rows = [];             // [{ item, need, have }] from the server
    global.task_stage = [];            // how much of each row you have placed but not locked in
    global.task_chest = array_create(CHEST_SLOTS, -1);
	
	global.locked_in = false;          // you are locked in at the extraction zone
    global.lock_ids = [];              // who is locked in (everyone's socket numbers)
    global.lock_total = 0;
    global.extract_msg = "";
    global.extract_msg_timer = 0;
}

function task_panel_h(_rows, _special = false) {
    return 132 + _rows * TASK_ROW_H + (_special ? TASK_ROW_H : 0);   // objective bases get one extra row for the reward
}

// opens a base's screen: the inventory, the chest on the left and the deposit panel on the right
function task_open(_b) {
    global.base_gui_open = true;
    global.inv_open = true;
    global.ui_mode = 2;
    global.task_bid = _b.base_id;
    global.task_special = _b.is_special;
    global.task_loaded = false;
    global.task_done = false;
    global.task_reward_taken = false;
    global.task_rows = [];
    global.task_stage = [];
    global.task_chest = array_create(CHEST_SLOTS, -1);

    var rows = array_length(base_defs(_b.kind, _b.is_special).need);
    global.asm_w = 340;
    global.asm_h = task_panel_h(rows, _b.is_special);
    global.left_w = chest_panel_w();
    global.left_h = chest_panel_h();
    if (instance_exists(obj_player)) obj_player.can_move = false;

    // ask the server for this base's requirements and chest
    var b = buffer_create(4, buffer_grow, 1);
    buffer_write(b, buffer_u8, 40);
    buffer_write(b, buffer_u8, _b.base_id);
    net_send_to_server(b);
    buffer_delete(b);
}

// is the mouse over the reward slot (objective bases only)?
function task_out_at(_mx, _my) {
    if (!global.task_loaded) return false;
    var sx = task_slot_x();
    var sy = task_slot_y(array_length(global.task_rows));       // the row after the requirements
    return point_in_rectangle(_mx, _my, sx, sy, sx + TASK_SLOT, sy + TASK_SLOT);
}

// lifts what you staged in a deposit slot onto the cursor (one stack at most, or just one item)
function task_pick_up(_row, _one) {
    if (!global.task_loaded) return;
    var have = global.task_stage[_row];
    if (have <= 0) return;
    var item = global.task_rows[_row].item;
    var n = _one ? 1 : min(have, global.item_db[$ item].max_stack);    // anything more stays staged
    global.task_stage[_row] -= n;
    obj_inventory.drag_from = -10 - _row;                              // remembers its row
    obj_inventory.drag_item = { item: item, count: n };
    obj_inventory.held_by_button = !_one;
}

// asks for the reward (a totem piece). it arrives on your cursor
function task_request_reward() {
    if (!global.task_loaded) return;
    if (!global.task_done) { base_say("Complete the objective to unlock this."); return; }
    if (global.task_reward_taken) { base_say("The reward has already been taken."); return; }
    global.chest_take_slot = -1;          // the reward doesn't come from a chest slot
    var b = buffer_create(4, buffer_grow, 1);
    buffer_write(b, buffer_u8, 37);
    buffer_write(b, buffer_u8, global.task_bid);
    net_send_to_server(b);
    buffer_delete(b);
}

// ---- server side ----
// rolls every base's requirements. called once when the host starts the game
function server_register_bases() {
    with (obj_server) ds_map_clear(base_tasks);
    var list = structures_generate(global.world_seed);
    for (var i = 0; i < array_length(list); i++) {
        var s = list[i];
        if (string_copy(s.type, 1, 5) != "base_" || s.type == "base_start") continue;

        var kind = string_copy(s.type, 6, string_length(s.type) - 5);     // "small", "medium" or "large"
        var special = variable_struct_exists(s, "special") && s.special;
        var def = base_defs(kind, special);

        var needs = [];
        for (var n = 0; n < array_length(def.need); n++) {
            var e = def.need[n];
            array_push(needs, { item: e.item, need: irandom_range(e.lo, e.hi), have: 0 });
        }
        obj_server.base_tasks[? i + 1] = { kind: kind, special: special, x: s.x, y: s.y, needs: needs, done: false, reward_taken: false, chest: undefined };
    }
}

// a base's requirements, progress and chest. to everyone, or to one player
function server_send_base_task(_bid, _socket = -1) {
    var t = obj_server.base_tasks[? _bid];
    if (is_undefined(t)) return;
    server_ensure_chest(t);

    var b = buffer_create(256, buffer_grow, 1);
    buffer_write(b, buffer_u8, 31);
    buffer_write(b, buffer_u8, _bid);
    buffer_write(b, buffer_u8, t.done ? 1 : 0);
    buffer_write(b, buffer_u8, t.reward_taken ? 1 : 0);
    buffer_write(b, buffer_u8, array_length(t.needs));
    for (var i = 0; i < array_length(t.needs); i++) {
        buffer_write(b, buffer_string, t.needs[i].item);
        buffer_write(b, buffer_u16, t.needs[i].need);
        buffer_write(b, buffer_u16, t.needs[i].have);
    }
    for (var c = 0; c < CHEST_SLOTS; c++) {
        var s = t.chest[c];
        if (is_struct(s)) {
            buffer_write(b, buffer_u8, 1);
            buffer_write(b, buffer_string, s.item);
            buffer_write(b, buffer_u16, s.count);
        } else {
            buffer_write(b, buffer_u8, 0);
        }
    }
    if (_socket == -1) server_broadcast(b);
    else network_send_packet(_socket, b, buffer_tell(b));
    buffer_delete(b);
}

// counts the completed bases (called whenever one is completed)
function boosts_recount() {
    var total = 0;
    var standard = 0;
    for (var i = 0; i < instance_number(obj_structure); i++) {
        var b = instance_find(obj_structure, i);
        if (b.has_task && b.completed) {
            total++;
            if (!b.is_special) standard++;
        }
    }
    global.boost_total = total;
    global.boost_standard = standard;
}

// ================= extraction lock-in, stats and the end screen =================
#macro DOWNED_MUST_LOCK_IN true    // true: ghosts (downed players) have to lock in too before the game can end. false: only living players matter

function extract_say(_text) {
    global.extract_msg = _text;
    global.extract_msg_timer = 120;
}

// lock in (or out) at the extraction zone. _inside = is your player inside the zone
function extract_toggle(_inside) {
    if (!instance_exists(obj_player)) return;
    var want = !global.locked_in;
    if (want && !obj_player.is_down && !_inside) {
        extract_say("Get inside the zone first.");
        return;
    }
    var b = buffer_create(4, buffer_grow, 1);
    buffer_write(b, buffer_u8, 74);
    buffer_write(b, buffer_u8, want ? 1 : 0);
    buffer_write(b, buffer_u8, (inv_count("totem") >= 1) ? 1 : 0);    // are you carrying the totem?
    net_send_to_server(b);
    buffer_delete(b);
}

// is that player (a socket number) locked in?
function lock_has(_pid) {
    for (var i = 0; i < array_length(global.lock_ids); i++) {
        if (global.lock_ids[i] == _pid) return true;
    }
    return false;
}

// call this from the revive code when you help bring someone back (it counts toward the Revives stat)
function stats_report_revive() {
    var b = buffer_create(4, buffer_grow, 1);
    buffer_write(b, buffer_u8, 42);
    net_send_to_server(b);
    buffer_delete(b);
}

// ---- server side ----
// one player's stats (made the first time it's needed)
function server_stats(_socket) {
    var s = obj_server.pstats[? _socket];
    if (is_undefined(s)) {
        s = {
    pieces: 0,
    deaths: 0,
    revived: 0,
    revives: 0,
    locked: false,
    has_totem: false,
    down: false,
    revive_progress: 0,
    revive_sync_clock: 0,
    last_helpers: 0
};
        obj_server.pstats[? _socket] = s;
    }
    return s;
}

function server_array_has(_arr, _value) {
    for (var i = 0; i < array_length(_arr); i++) {
        if (_arr[i] == _value) return true;
    }
    return false;
}

// tells everyone who is locked in
function server_send_lock_state() {
    var ids = [];
    for (var i = 0; i < ds_list_size(obj_server.clients); i++) {
        var c = obj_server.clients[| i];
        if (server_stats(c).locked) array_push(ids, c);
    }
    var b = buffer_create(64, buffer_grow, 1);
    buffer_write(b, buffer_u8, 40);
    buffer_write(b, buffer_u8, ds_list_size(obj_server.clients));
    buffer_write(b, buffer_u8, array_length(ids));
    for (var k = 0; k < array_length(ids); k++) buffer_write(b, buffer_u16, ids[k]);
    server_broadcast(b);
    buffer_delete(b);
}

// everyone has locked in: work out the stats and send everyone to the end screen
function server_end_game() {
    obj_server.game_won = true;

    // the team's facts
    var pieces_got = 0;
    var k = ds_map_find_first(obj_server.base_tasks);
    while (!is_undefined(k)) {
        var t = obj_server.base_tasks[? k];
        if (t.special && t.reward_taken) pieces_got++;
        k = ds_map_find_next(obj_server.base_tasks, k);
    }
    pieces_got = min(pieces_got, 3);
    var assembled = obj_server.base_restored;
    var retrieved = false;
    for (var i = 0; i < ds_list_size(obj_server.clients); i++) {
        var st = server_stats(obj_server.clients[| i]);
        if (st.locked && st.has_totem) retrieved = true;
    }
    var tier = pieces_got * 20;
    if (assembled) tier = retrieved ? 100 : 80;

    var b = buffer_create(256, buffer_grow, 1);
    buffer_write(b, buffer_u8, 43);
    buffer_write(b, buffer_u8, ds_list_size(obj_server.clients));
    for (var p = 0; p < ds_list_size(obj_server.clients); p++) {
        var c = obj_server.clients[| p];
        var s = server_stats(c);

        // contribution: completed bases this player put materials into
        var contrib = 0;
        var bk = ds_map_find_first(obj_server.base_tasks);
        while (!is_undefined(bk)) {
            var bt = obj_server.base_tasks[? bk];
            if (bt.done && variable_struct_exists(bt, "contributors") && server_array_has(bt.contributors, c)) contrib++;
            bk = ds_map_find_next(obj_server.base_tasks, bk);
        }

        var net_deaths = max(0, s.deaths - s.revived);          // a death that was revived doesn't cost points
        var final_score = clamp(tier - 5 * net_deaths, 0, 100);
        var pname = obj_server.names[? c];
        if (is_undefined(pname)) pname = "Player";

        buffer_write(b, buffer_string, pname);
        buffer_write(b, buffer_u8, contrib);
        buffer_write(b, buffer_u8, s.pieces);
        buffer_write(b, buffer_u8, s.deaths);
        buffer_write(b, buffer_u8, s.revives);
        buffer_write(b, buffer_u8, final_score);
    }
    buffer_write(b, buffer_u8, pieces_got);
    buffer_write(b, buffer_u8, assembled ? 1 : 0);
    buffer_write(b, buffer_u8, retrieved ? 1 : 0);
    server_broadcast(b);
    buffer_delete(b);
}

// can this item be used from the inventory (right click)?
function item_is_usable(_item) {
    return (_item == "medkit" || _item == "apple" || _item == "berry" || _item == "fish");
}

// a short message under the inventory (health already full, and so on)
function inv_say(_text) {
    obj_inventory.use_msg = _text;
    obj_inventory.use_msg_timer = 90;
}

// uses one item from an inventory slot. returns true if it was used
function item_use(_slot) {
    var s = global.inv_slots[_slot];
    if (!is_struct(s)) return false;

    if (s.item == "medkit") {
        if (!instance_exists(obj_player)) return false;
        if (obj_player.hp <= 0) { inv_say("You can't use that while down."); return false; }
        if (obj_player.hp >= obj_player.hp_max) { inv_say("Your health is already full."); return false; }

        obj_player.hp = obj_player.hp_max;       // full health. the player's Step event tells the server
        s.count -= 1;
        if (s.count <= 0) global.inv_slots[_slot] = -1;
        inv_say("Health restored!");
        return true;
    }
	if (s.item == "apple" || s.item == "berry" || s.item == "fish") {
	    if (!instance_exists(obj_player)) return false;
	    if (obj_player.hp <= 0) { inv_say("You can't use that while down."); return false; }
	    if (obj_player.hp >= obj_player.hp_max) { inv_say("Your health is already full."); return false; }

	    var heal_amount = 0;

	    if (s.item == "apple" || s.item == "fish") heal_amount = 10;
	    if (s.item == "berry") heal_amount = 5;

	    obj_player.hp = min(obj_player.hp + heal_amount, obj_player.hp_max);

	    s.count -= 1;
	    if (s.count <= 0) global.inv_slots[_slot] = -1;

	    inv_say("You restored " + string(heal_amount) + " health!");
	    return true;
	}
    return false;
}

// message 44: a downed player's imprint appears (_on = true) or goes away (_on = false)
function server_write_marker(_b, _pid, _on, _x, _y) {
    var nm = obj_server.names[? _pid];
    if (is_undefined(nm)) nm = "";
    buffer_write(_b, buffer_u8, 44);
    buffer_write(_b, buffer_u16, _pid);
    buffer_write(_b, buffer_u8, _on ? 1 : 0);
    buffer_write(_b, buffer_f32, _x);
    buffer_write(_b, buffer_f32, _y);
    buffer_write(_b, buffer_string, nm);
}

// tells everyone
function server_send_marker(_pid, _on, _x, _y) {
    var b = buffer_create(32, buffer_grow, 1);
    server_write_marker(b, _pid, _on, _x, _y);
    server_broadcast(b);
    buffer_delete(b);
}

// tells a newcomer about every imprint that already exists
function server_send_markers(_socket) {
    with (obj_server) {
        var k = ds_map_find_first(pstats);
        while (!is_undefined(k)) {
            var st = pstats[? k];
            if (st.down && variable_struct_exists(st, "mx")) {
                var b = buffer_create(32, buffer_grow, 1);
                server_write_marker(b, k, true, st.mx, st.my);
                network_send_packet(_socket, b, buffer_tell(b));
                buffer_delete(b);
            }
            k = ds_map_find_next(pstats, k);
        }
    }
}

function server_process_revivals() {

    if (obj_server.game_won || obj_server.game_lost) return;

    var dt = delta_time / 1000000;

    for (var i = 0; i < ds_list_size(obj_server.clients); i++) {

        var victim = obj_server.clients[| i];
        var vst = server_stats(victim);

        if (!vst.down) continue;

        var helpers = 0;

        // Count living players near the corpse
        for (var j = 0; j < ds_list_size(obj_server.clients); j++) {

            var helper = obj_server.clients[| j];

            if (helper == victim) continue;

            var hst = server_stats(helper);

            if (hst.down || hst.locked) continue;

            var hp_pos = obj_server.positions[? helper];

            if (is_undefined(hp_pos)) continue;

            if (point_distance(
                hp_pos[0], hp_pos[1],
                vst.mx, vst.my
            ) <= obj_server.revive_range) {
                helpers++;
            }
        }

        // Nobody helping: reset the progress
        if (helpers <= 0) {

            vst.revive_progress = 0;

        } else {

            // One helper = 1/sec
            // Every additional helper = +0.5/sec
            var speeds = 1 + (helpers - 1) * 0.5;

			vst.revive_progress += speeds * dt;
			//vst.revive_progress = min(vst.revive_progress, 20);
        }

        vst.revive_progress = min(
            vst.revive_progress,
            obj_server.revive_required
        );

        // Synchronize bar updates at approximately 10 Hz per corpse
        vst.revive_sync_clock += dt;

        if (vst.revive_sync_clock >= 0.1 || helpers != vst.last_helpers) {

            vst.revive_sync_clock = 0;
            vst.last_helpers = helpers;

            var pb = buffer_create(16, buffer_grow, 1);

            buffer_write(pb, buffer_u8, 47);
            buffer_write(pb, buffer_u16, victim);
            buffer_write(pb, buffer_f32, vst.revive_progress);
            buffer_write(pb, buffer_u8, helpers);

            server_broadcast(pb);
            buffer_delete(pb);
        }

        // Finished!
        if (vst.revive_progress >= obj_server.revive_required) {

            vst.down = false;
            vst.revived++;

            vst.revive_progress = 0;
            vst.last_helpers = 0;

            vst.locked = false;
            vst.has_totem = false;

            // Tell the revived player to restore health
            var rb = buffer_create(1, buffer_grow, 1);

            buffer_write(rb, buffer_u8, 45);

            network_send_packet(victim, rb, buffer_tell(rb));
            buffer_delete(rb);

            // Remove corpse for everyone
            server_send_marker(victim, false, 0, 0);

            // Refresh extraction status
            server_send_lock_state();

            // Tell everyone about the revival
            var revb = buffer_create(4, buffer_grow, 1);

            buffer_write(revb, buffer_u8, 75);   // was 46, which clients read as "avatar look" (3 extra bytes)
            buffer_write(revb, buffer_u16, victim);

            server_broadcast(revb);
            buffer_delete(revb);
        }
    }
}

function server_check_all_down() {

    if (obj_server.game_won || obj_server.game_lost) return;

    var total = ds_list_size(obj_server.clients);

    if (total <= 0) return;

    var everyone_down = true;

    for (var i = 0; i < total; i++) {

        var pid = obj_server.clients[| i];
        var st = server_stats(pid);

        if (!st.down) {
            everyone_down = false;
            break;
        }
    }

    if (everyone_down) {
        server_end_game(false);
    }
}