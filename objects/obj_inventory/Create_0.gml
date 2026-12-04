inventory_init();
slot_size = 56;
pad = 6;
drag_from = -1;
drag_item = -1;
hover_slot = -1;
held_by_button = false;    // true while the mouse button is still down from picking a stack up
ui_alpha = 0.35;           // how see-through the panels are (0 = invisible, 1 = solid)
panel_x = 0;
panel_y = 0;
panel_w = 0;
panel_h = 0;

slot_x = function(i) { return panel_x + pad + (i mod global.inv_cols) * (slot_size + pad); };
slot_y = function(i) { return panel_y + 30 + pad + (i div global.inv_cols) * (slot_size + pad); };

place_held = function(target) {
    var t = global.inv_slots[target];
    if (drag_from < 0) {
        // the stack came from outside the inventory (a chest, the base or a deposit slot)
        var max_stack = global.item_db[$ drag_item.item].max_stack;
        if (!is_struct(t)) {
            var put_n = min(drag_item.count, max_stack);               // never more than one stack in a slot
            global.inv_slots[target] = { item: drag_item.item, count: put_n };
            drag_item.count -= put_n;
            if (drag_item.count <= 0) {
                drag_from = -1;
                drag_item = -1;
            }
        } else if (t.item == drag_item.item) {
            var space_left = max_stack - t.count;
            var moved_in = min(space_left, drag_item.count);
            t.count += moved_in;
            drag_item.count -= moved_in;
            if (drag_item.count <= 0) {
                drag_from = -1;
                drag_item = -1;
            }
        }
        return;
    }
    if (is_struct(t) && t.item == drag_item.item) {
        var space = global.item_db[$ t.item].max_stack - t.count;
        var moved = min(space, drag_item.count);
        t.count += moved;
        drag_item.count -= moved;
        if (drag_item.count > 0) global.inv_slots[drag_from] = drag_item;
    } else {
        global.inv_slots[drag_from] = t;
        global.inv_slots[target] = drag_item;
    }
    drag_from = -1;
    drag_item = -1;
};

// put whatever is on the cursor back where it came from (or into the bag if it came from outside)
return_held = function() {
    if (drag_from >= 0 && !is_struct(global.inv_slots[drag_from])) {
        global.inv_slots[drag_from] = drag_item;
    } else {
        var back_left = inventory_add(drag_item.item, drag_item.count);
        if (back_left > 0) drop_item(drag_item.item, back_left);
    }
    drag_from = -1;
    drag_item = -1;
    held_by_button = false;
};

use_msg = "";
use_msg_timer = 0;