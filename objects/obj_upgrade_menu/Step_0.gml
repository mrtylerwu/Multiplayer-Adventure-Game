
// Press TAB to open or close
if (keyboard_check_pressed(vk_tab)) {
    menu_open = !menu_open;
}

// Prevent the inventory from opening over the menu
if (!menu_open) exit;

// Get GUI dimensions
var gw = display_get_gui_width();
var gh = display_get_gui_height();

var pw = min(panel_width, gw);
var gx = gw - pw;

var card_h = max(40, min(95,
    (gh - card_start_y - 55 - 3 * card_gap) / 4
));

// Handle clicking
if (mouse_check_button_pressed(mb_left)) {

    var mx = device_mouse_x_to_gui(0);
    var my = device_mouse_y_to_gui(0);

    if (mx >= gx && mx <= gw) {

        // Check each upgrade button
        for (var i = 0; i < 4; i++) {

            var cy = card_start_y +
                i * (card_h + card_gap);

            var bx1 = gw - min(135, pw * 0.42);
            var by1 = cy + card_h - 32;
            var bx2 = gw - 20;
            var by2 = cy + card_h - 6;

            if (point_in_rectangle(
                mx, my, bx1, by1, bx2, by2
            )) {

                var level = global.upgrade_levels[i];
                var cost = get_cost(i);

                // Use existing Ore inventory item
                var ore = inv_count("ore");

                if (level < max_level && ore >= cost) {

                    // Remove Ore from inventory
                    inv_take("ore", cost);

                    // Apply the upgrade
                    global.upgrade_levels[i]++;
					
					// Send the new upgrade level to the server
					var b = buffer_create(8, buffer_grow, 1);

					buffer_write(b, buffer_u8, 70);
					buffer_write(b, buffer_u8, i);
					buffer_write(b, buffer_u8, global.upgrade_levels[i]);

					net_send_to_server(b);
					buffer_delete(b);


                    show_debug_message(
                        upgrade_names[i] +
                        " upgraded to Level " +
                        string(global.upgrade_levels[i])
                    );

                } else {
                    show_debug_message(
                        "Not enough Ore or upgrade is MAX."
                    );
                }

                break;
            }
        }
    }
}
