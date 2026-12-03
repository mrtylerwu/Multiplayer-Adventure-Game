if (!global.inv_open) exit;

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

// panel background and title
draw_set_alpha(ui_alpha);
draw_set_color(c_black);
draw_rectangle(panel_x, panel_y, panel_x + panel_w, panel_y + panel_h, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_text(panel_x + pad, panel_y + 6, "Inventory");

// slots
for (var i = 0; i < array_length(global.inv_slots); i++) {
    var sx = slot_x(i);
    var sy = slot_y(i);

    // slot background (a bit brighter under the mouse)
    draw_set_alpha(i == hover_slot ? ui_alpha + 0.25 : ui_alpha);
    draw_set_color(c_dkgray);
    draw_rectangle(sx, sy, sx + slot_size, sy + slot_size, false);

    // slot outline
    draw_set_alpha(0.6);
    draw_set_color(c_white);
    draw_rectangle(sx, sy, sx + slot_size, sy + slot_size, true);

    // back to full alpha for icons and text
    draw_set_alpha(1);

    var s = global.inv_slots[i];
    if (is_struct(s)) {
        draw_item_icon(s.item, sx + slot_size / 2, sy + slot_size / 2, slot_size - 12, 1);
        if (s.count > 1) {
            draw_set_halign(fa_right);
            draw_set_valign(fa_bottom);
            draw_text(sx + slot_size - 4, sy + slot_size - 2, string(s.count));
            draw_set_halign(fa_left);
            draw_set_valign(fa_top);
        }
    }
}

// the stack you're carrying follows the mouse
if (drag_from != -1) {
    draw_item_icon(drag_item.item, mx, my, slot_size - 12, 0.9);
    draw_text(mx + 12, my + 12, string(drag_item.count));
    var on_asm = global.base_gui_open && point_in_rectangle(mx, my, global.asm_x, global.asm_y, global.asm_x + global.asm_w, global.asm_y + global.asm_h);
	var on_left = global.base_gui_open && global.left_w > 0 && point_in_rectangle(mx, my, global.left_x, global.left_y, global.left_x + global.left_w, global.left_y + global.left_h);
	if (!point_in_rectangle(mx, my, panel_x, panel_y, panel_x + panel_w, panel_y + panel_h) && !on_asm && !on_left) {
        draw_text(mx + 12, my + 32, "Click: drop all   Right-click: drop 1");
    }
}

// name tooltip when hovering a stack (usable items say how to use them)
else if (hover_slot != -1 && is_struct(global.inv_slots[hover_slot])) {
    var tip_item = global.inv_slots[hover_slot].item;
    var tip = global.item_db[$ tip_item].name;
    if (item_is_usable(tip_item)) tip += " (right click to use)";
    draw_text(mx + 14, my + 14, tip);
}

// message from using an item
if (use_msg_timer > 0) {
    draw_set_halign(fa_center);
    draw_set_color(c_black);
    draw_text(panel_x + panel_w / 2 + 1, panel_y + panel_h + 11, use_msg);
    draw_set_color(c_yellow);
    draw_text(panel_x + panel_w / 2, panel_y + panel_h + 10, use_msg);
    draw_set_halign(fa_left);
    draw_set_color(c_white);
}

/*if (!global.inv_open) exit;

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

// panel
draw_set_alpha(ui_alpha);
draw_set_color(c_black);
draw_rectangle(panel_x, panel_y, panel_x + panel_w, panel_y + panel_h, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_text(panel_x + pad, panel_y + 6, "Inventory");

// slots
for (var i = 0; i < array_length(global.inv_slots); i++) {
    var sx = slot_x(i);
    var sy = slot_y(i);

    // slot background (a bit brighter under the mouse)
    draw_set_alpha(i == hover_slot ? ui_alpha + 0.25 : ui_alpha);
    draw_set_color(c_dkgray);
    draw_rectangle(sx, sy, sx + slot_size, sy + slot_size, false);

    // slot outline
    draw_set_alpha(0.6);
    draw_set_color(c_white);
    draw_rectangle(sx, sy, sx + slot_size, sy + slot_size, true);

    // back to full alpha for icons and text
    draw_set_alpha(1);

    var s = global.inv_slots[i];
    if (is_struct(s)) {
        draw_item_icon(s.item, sx + slot_size / 2, sy + slot_size / 2, slot_size - 12, 1);
        if (s.count > 1) {
            draw_set_halign(fa_right);
            draw_set_valign(fa_bottom);
            draw_text(sx + slot_size - 4, sy + slot_size - 2, string(s.count));
            draw_set_halign(fa_left);
            draw_set_valign(fa_top);
        }
    }
}

// the stack you're dragging follows the mouse
/*if (drag_from != -1) {
    draw_item_icon(drag_item.item, mx, my, slot_size - 12, 0.9);
    draw_text(mx + 12, my + 12, string(drag_item.count));
}
// name tooltip when hovering a stack
else if (hover_slot != -1 && is_struct(global.inv_slots[hover_slot])) {
    draw_text(mx + 14, my + 14, global.item_db[$ global.inv_slots[hover_slot].item].name);
}//end comment* /

if (drag_from != -1) {
    draw_item_icon(drag_item.item, mx, my, slot_size - 12, 0.9);
    draw_text(mx + 12, my + 12, string(drag_item.count));
    if (!point_in_rectangle(mx, my, panel_x, panel_y, panel_x + panel_w, panel_y + panel_h)) {
        draw_text(mx + 12, my + 32, "Click: drop all   Right-click: drop 1");
    }
}*/