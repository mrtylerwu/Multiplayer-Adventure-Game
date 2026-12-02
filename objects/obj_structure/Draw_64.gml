if (!has_task || !global.base_gui_open || global.task_bid != base_id) exit;

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);
var ua = instance_exists(obj_inventory) ? obj_inventory.ui_alpha : 0.35;   // same see-through look as the inventory
var gold = make_colour_rgb(214, 178, 70);

// ===== the chest, on the left =====
var lx = global.left_x;
var ly = global.left_y;
draw_set_alpha(ua);
draw_set_color(c_black);
draw_rectangle(lx, ly, lx + global.left_w, ly + global.left_h, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_rectangle(lx, ly, lx + global.left_w, ly + global.left_h, true);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_text(lx + CHEST_PAD, ly + 6, "Chest");

var chest_hot = chest_slot_at(mx, my);
for (var i = 0; i < CHEST_SLOTS; i++) {
    var kx = chest_slot_x(i);
    var ky = chest_slot_y(i);
    draw_set_alpha(i == chest_hot ? ua + 0.25 : ua);
    draw_set_color(c_dkgray);
    draw_rectangle(kx, ky, kx + CHEST_SLOT_PX, ky + CHEST_SLOT_PX, false);
    draw_set_alpha(0.6);
    draw_set_color(c_white);
    draw_rectangle(kx, ky, kx + CHEST_SLOT_PX, ky + CHEST_SLOT_PX, true);
    draw_set_alpha(1);

    var cs = global.task_chest[i];
    if (is_struct(cs)) {
        draw_item_icon(cs.item, kx + CHEST_SLOT_PX / 2, ky + CHEST_SLOT_PX / 2, CHEST_SLOT_PX - 12, 1);
        if (cs.count > 1) {
            draw_set_halign(fa_right);
            draw_set_valign(fa_bottom);
            draw_text(kx + CHEST_SLOT_PX - 4, ky + CHEST_SLOT_PX - 2, string(cs.count));
            draw_set_halign(fa_left);
            draw_set_valign(fa_top);
        }
    }
}

// ===== the deposit panel, on the right =====
var ax = global.asm_x;
var ay = global.asm_y;
var aw = global.asm_w;
var ah = global.asm_h;

draw_set_alpha(ua);
draw_set_color(c_black);
draw_rectangle(ax, ay, ax + aw, ay + ah, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_rectangle(ax, ay, ax + aw, ay + ah, true);

var title = string_upper(string_char_at(kind, 1)) + string_delete(kind, 1, 1) + " Base";
if (is_special) title += "  (Objective)";
draw_text(ax + 6, ay + 6, title);

// the X button, top right
var x_left = ax + aw - 38;
var x_top = ay + 10;
draw_set_color(point_in_rectangle(mx, my, x_left, x_top, x_left + 28, x_top + 28) ? c_red : c_gray);
draw_rectangle(x_left, x_top, x_left + 28, x_top + 28, false);
draw_set_color(c_white);
draw_rectangle(x_left, x_top, x_left + 28, x_top + 28, true);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text(x_left + 14, x_top + 14, "X");
draw_set_halign(fa_left);
draw_set_valign(fa_top);

if (!global.task_loaded) {
    draw_set_halign(fa_center);
    draw_set_color(c_ltgray);
    draw_text(ax + aw / 2, ay + 70, "Loading...");
    draw_set_halign(fa_left);
} else {
    // one row per thing the base needs
    for (var r = 0; r < array_length(global.task_rows); r++) {
        var row = global.task_rows[r];
        var staged = global.task_stage[r];
        var to_go = max(0, row.need - row.have - staged);
        var covered = (row.have + staged >= row.need);
        var rx = task_slot_x();
        var ry = task_slot_y(r);
        var r_hot = point_in_rectangle(mx, my, rx, ry, rx + TASK_SLOT, ry + TASK_SLOT);

        draw_set_alpha(r_hot ? ua + 0.25 : ua);
        draw_set_color(c_dkgray);
        draw_rectangle(rx, ry, rx + TASK_SLOT, ry + TASK_SLOT, false);
        draw_set_alpha(0.7);
        draw_set_color(covered ? c_lime : c_white);
        draw_rectangle(rx, ry, rx + TASK_SLOT, ry + TASK_SLOT, true);
        draw_set_alpha(1);

        draw_item_icon(row.item, rx + TASK_SLOT / 2, ry + TASK_SLOT / 2, TASK_SLOT - 10, covered ? 1 : 0.4);
        if (staged > 0) {
            draw_set_halign(fa_right);
            draw_set_valign(fa_bottom);
            draw_set_color(c_white);
            draw_text(rx + TASK_SLOT - 3, ry + TASK_SLOT - 1, string(staged));
            draw_set_halign(fa_left);
            draw_set_valign(fa_top);
        }

        var iname = global.item_db[$ row.item].name;
        if (row.have >= row.need) {
            draw_set_color(c_lime);
            draw_text(rx + TASK_SLOT + 12, ry + 4, iname + ":  done");
        } else if (to_go == 0) {
            draw_set_color(c_lime);
            draw_text(rx + TASK_SLOT + 12, ry + 4, iname + ":  ready to lock in");
        } else {
            draw_set_color(c_white);
            draw_text(rx + TASK_SLOT + 12, ry + 4, iname + ":  need " + string(to_go));
        }
        draw_set_color(c_ltgray);
        draw_text_transformed(rx + TASK_SLOT + 12, ry + 28, "staged " + string(staged) + "   locked in " + string(row.have) + " / " + string(row.need), 0.75, 0.75, 0);
    }

    // the reward slot (objective bases only): greyed out until the objective is complete
    if (global.task_special) {
        var ox = task_slot_x();
        var oy = task_slot_y(array_length(global.task_rows));
        var reward_item = base_reward_item(kind);
        var reward_ready = global.task_done && !global.task_reward_taken;
        var o_hot = reward_ready && point_in_rectangle(mx, my, ox, oy, ox + TASK_SLOT, oy + TASK_SLOT);

        draw_set_alpha(o_hot ? ua + 0.25 : ua);
        draw_set_color(c_dkgray);
        draw_rectangle(ox, oy, ox + TASK_SLOT, oy + TASK_SLOT, false);
        draw_set_alpha(0.7);
        draw_set_color(reward_ready ? gold : c_gray);
        draw_rectangle(ox, oy, ox + TASK_SLOT, oy + TASK_SLOT, true);
        draw_set_alpha(1);

        if (!global.task_reward_taken) {
            if (reward_ready) draw_item_icon(reward_item, ox + TASK_SLOT / 2, oy + TASK_SLOT / 2, TASK_SLOT - 10, 1);
            else draw_item_icon_tint(reward_item, ox + TASK_SLOT / 2, oy + TASK_SLOT / 2, TASK_SLOT - 10, 0.5, c_gray);
        }

        draw_set_color(reward_ready ? gold : c_white);
        draw_text(ox + TASK_SLOT + 12, oy + 4, "Reward");
        var reward_note = "complete the objective to unlock";
        if (reward_ready) reward_note = "ready: drag it into your inventory";
        if (global.task_reward_taken) reward_note = "taken";
        draw_set_color(c_ltgray);
        draw_text_transformed(ox + TASK_SLOT + 12, oy + 28, reward_note, 0.75, 0.75, 0);
    }

    // status line above the button
    draw_set_halign(fa_center);
    if (global.task_done) {
        draw_set_color(c_lime);
        draw_text_transformed(ax + aw / 2, task_btn_y() - 26, "This base is complete!", 0.9, 0.9, 0);
    } else {
        draw_set_color(c_ltgray);
        draw_text_transformed(ax + aw / 2, task_btn_y() - 26, "Drag a stack onto a slot   (right click = one)", 0.75, 0.75, 0);
    }
    draw_set_halign(fa_left);

    // the DEPOSIT button
    var any_staged = false;
    for (var q = 0; q < array_length(global.task_stage); q++) {
        if (global.task_stage[q] > 0) any_staged = true;
    }
    var bx = task_btn_x();
    var by0 = task_btn_y();
    var over = point_in_rectangle(mx, my, bx, by0, bx + TASK_BTN_W, by0 + TASK_BTN_H);
    if (global.task_done) draw_set_color(make_colour_rgb(70, 70, 70));
    else if (any_staged) draw_set_color(over ? make_colour_rgb(90, 210, 100) : make_colour_rgb(50, 160, 60));
    else draw_set_color(over ? make_colour_rgb(100, 100, 100) : make_colour_rgb(80, 80, 80));
    draw_rectangle(bx, by0, bx + TASK_BTN_W, by0 + TASK_BTN_H, false);
    draw_set_color(c_white);
    draw_rectangle(bx, by0, bx + TASK_BTN_W, by0 + TASK_BTN_H, true);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(bx + TASK_BTN_W / 2, by0 + TASK_BTN_H / 2, global.task_done ? "COMPLETE" : "DEPOSIT");
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// popup (wrong item, slot full, locked reward, and so on)
if (global.base_msg_timer > 0) {
    var pw = aw - 50;
    var ph = 46;
    var px = ax + (aw - pw) / 2;
    var py = ay + ah / 2 - ph / 2;
    draw_set_alpha(0.92);
    draw_set_color(c_black);
    draw_rectangle(px, py, px + pw, py + ph, false);
    draw_set_alpha(1);
    draw_set_color(c_yellow);
    draw_rectangle(px, py, px + pw, py + ph, true);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(ax + aw / 2, py + ph / 2, global.base_msg);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// tooltip for the chest slot under the mouse
if (chest_hot != -1 && is_struct(global.task_chest[chest_hot]) && obj_inventory.drag_from == -1) {
    draw_set_color(c_white);
    draw_text(mx + 14, my + 14, global.item_db[$ global.task_chest[chest_hot].item].name);
}

// the stack you're carrying stays on top of these panels
if (instance_exists(obj_inventory) && obj_inventory.drag_from != -1) {
    draw_item_icon(obj_inventory.drag_item.item, mx, my, 44, 0.9);
}

draw_set_color(c_white);
draw_set_alpha(1);