// obj_inventory, Step
if (use_msg_timer > 0) use_msg_timer--;
// closed while carrying a stack (E, Esc or the X on a base screen): put it away
if (!global.inv_open && drag_from != -1) return_held();

// E opens and closes the inventory. on a base screen it closes the whole screen
if (keyboard_check_pressed(ord("E"))) {
    if (global.base_gui_open) {
        base_close_gui();
    } else {
        global.inv_open = !global.inv_open;
        if (instance_exists(obj_player)) obj_player.can_move = !global.inv_open;
    }
}
if (!global.inv_open) exit;

// layout, centered on screen: [chest] [inventory] [base panel]
panel_w = global.inv_cols * (slot_size + pad) + pad;
panel_h = global.inv_rows * (slot_size + pad) + pad + 30;
var gui_w = display_get_gui_width();
var gui_h = display_get_gui_height();
var right_w = global.base_gui_open ? global.asm_gap + global.asm_w : 0;
var left_w2 = (global.base_gui_open && global.left_w > 0) ? global.left_w + global.asm_gap : 0;
var start_x = (gui_w - (left_w2 + panel_w + right_w)) / 2;
panel_x = start_x + left_w2;
panel_y = (gui_h - panel_h) / 2;
if (global.base_gui_open) {
    global.asm_x = panel_x + panel_w + global.asm_gap;
    global.asm_y = (gui_h - global.asm_h) / 2;
    if (global.left_w > 0) {
        global.left_x = start_x;
        global.left_y = (gui_h - global.left_h) / 2;
    }
}

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);
var over_panel = point_in_rectangle(mx, my, panel_x, panel_y, panel_x + panel_w, panel_y + panel_h);

// the panels on the sides (only on a base screen)
var over_asm = false;
var over_left = false;
var asm_hover = -1;       // starter base: the assembly slot under the mouse
var task_hover = -1;      // task base: the deposit slot under the mouse
var chest_hover = -1;     // task base: the chest slot under the mouse
var out_hover = false;    // task base: the reward slot
if (global.base_gui_open) {
    over_asm = point_in_rectangle(mx, my, global.asm_x, global.asm_y, global.asm_x + global.asm_w, global.asm_y + global.asm_h);
    if (global.ui_mode == 2) {
        task_hover = task_slot_at(mx, my);
        chest_hover = chest_slot_at(mx, my);
        out_hover = global.task_special && task_out_at(mx, my);
        over_left = point_in_rectangle(mx, my, global.left_x, global.left_y, global.left_x + global.left_w, global.left_y + global.left_h);
    } else {
        asm_hover = base_slot_at(mx, my);
    }
}
var over_ui = over_panel || over_asm || over_left;

// which inventory slot is the mouse over?
hover_slot = -1;
for (var i = 0; i < array_length(global.inv_slots); i++) {
    if (point_in_rectangle(mx, my, slot_x(i), slot_y(i), slot_x(i) + slot_size, slot_y(i) + slot_size)) {
        hover_slot = i;
        break;
    }
}

var holding = (drag_from != -1);

// LEFT PRESS
if (mouse_check_button_pressed(mb_left)) {
    if (!holding) {
        if (hover_slot != -1 && is_struct(global.inv_slots[hover_slot])) {
            // pick up a stack
            drag_from = hover_slot;
            drag_item = global.inv_slots[hover_slot];
            global.inv_slots[hover_slot] = -1;
            held_by_button = true;
        } else if (task_hover != -1) {
            task_pick_up(task_hover, false);                    // lift what's staged in that slot onto the cursor
        } else if (chest_hover != -1) {
            chest_request_take(chest_hover, false);             // lift the stack out of the chest
        } else if (out_hover) {
            task_request_reward();                              // the reward lands on your cursor
        }
    } else if (!over_ui) {
        // carrying a stack, clicked outside every panel: drop the whole stack
        drop_item(drag_item.item, drag_item.count);
        drag_from = -1;
        drag_item = -1;
    } else if (asm_hover != -1) {
        // starter base: put one piece into an assembly slot
        if (base_deposit(asm_hover, drag_item.item)) {
            drag_item.count -= 1;
            if (drag_item.count <= 0) {
                drag_from = -1;
                drag_item = -1;
            }
        }
    } else if (task_hover != -1) {
        // task base: stage as much as the slot still needs
        var staged_n = task_stage_add(task_hover, drag_item.item, drag_item.count);
        drag_item.count -= staged_n;
        if (drag_item.count <= 0) {
            drag_from = -1;
            drag_item = -1;
        }
    } else if (chest_hover != -1) {
        // put the whole stack in the chest
        var sent_n = chest_request_put(chest_hover, drag_item.item, drag_item.count);
        drag_item.count -= sent_n;
        if (drag_item.count <= 0) {
            drag_from = -1;
            drag_item = -1;
        }
    } else if (out_hover) {
        base_say("That slot only gives a reward.");
    } else if (hover_slot != -1) {
        place_held(hover_slot);
    }
}

// LEFT RELEASE (only matters right after picking something up)
if (mouse_check_button_released(mb_left) && held_by_button) {
    held_by_button = false;
    if (drag_from != -1) {
        if (!over_ui) {
            drop_item(drag_item.item, drag_item.count);        // dragged out of every panel
            drag_from = -1;
            drag_item = -1;
        } else if (asm_hover != -1) {
            if (drag_from >= 0) {
                // dragged onto a starter base slot
                if (base_deposit(asm_hover, drag_item.item)) drag_item.count -= 1;
                if (drag_item.count > 0) global.inv_slots[drag_from] = drag_item;
                drag_from = -1;
                drag_item = -1;
            } else {
                base_say("Put the totem in your inventory.");
            }
        } else if (task_hover != -1) {
            // released on the slot it was lifted from = a click, so nothing happens here
            if (drag_from != -10 - task_hover) {
                var staged_d = task_stage_add(task_hover, drag_item.item, drag_item.count);
                drag_item.count -= staged_d;
                if (drag_item.count > 0) return_held();        // whatever didn't fit goes back
                else { drag_from = -1; drag_item = -1; }
            }
        } else if (chest_hover != -1) {
            // released on the chest slot it was lifted from = a click, so it stays on the cursor
            if (drag_from != -100 - chest_hover) {
                var sent_d = chest_request_put(chest_hover, drag_item.item, drag_item.count);
                drag_item.count -= sent_d;
                if (drag_item.count > 0) return_held();
                else { drag_from = -1; drag_item = -1; }
            }
            if (drag_item.count > 0) return_held();
            else { drag_from = -1; drag_item = -1; }
        } else if (hover_slot != -1 && hover_slot != drag_from) {
            place_held(hover_slot);                            // classic drag and drop
        }

        // released without dropping it anywhere: that was a click
        if (drag_from != -1 && !ITEM_CLICK_CARRY) return_held();   // drag-only mode: a plain click puts it back
        // (click-carry mode: it keeps following the cursor until you click a slot)
    }
}

// RIGHT CLICK
if (mouse_check_button_pressed(mb_right)) {
    if (holding && !over_ui) {
        // outside every panel: drop one
        drop_item(drag_item.item, 1);
        drag_item.count -= 1;
        if (drag_item.count <= 0) {
            drag_from = -1;
            drag_item = -1;
            held_by_button = false;
        }
    } else if (holding && task_hover != -1) {
        var staged_one = task_stage_add(task_hover, drag_item.item, 1);       // stage one
        drag_item.count -= staged_one;
        if (drag_item.count <= 0) {
            drag_from = -1;
            drag_item = -1;
            held_by_button = false;
        }
    } else if (holding && chest_hover != -1) {
        var sent_one = chest_request_put(chest_hover, drag_item.item, 1);     // put one in the chest
        drag_item.count -= sent_one;
        if (drag_item.count <= 0) {
            drag_from = -1;
            drag_item = -1;
            held_by_button = false;
        }
    } else if (!holding && task_hover != -1) {
        task_pick_up(task_hover, true);                                       // lift one staged item
    } else if (!holding && chest_hover != -1) {
        chest_request_take(chest_hover, true);                                // lift one out of the chest
    } else if (!holding && hover_slot != -1 && is_struct(global.inv_slots[hover_slot]) && item_is_usable(global.inv_slots[hover_slot].item)) {
        item_use(hover_slot);                                                 // right click an item to use it
    }
}
