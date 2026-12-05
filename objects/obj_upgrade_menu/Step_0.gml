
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
    (gh - card_start_y - 215 - 3 * card_gap) / 4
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


// ========================================
// MEDKIT CRAFTING
// ========================================

if (menu_open && mouse_check_button_pressed(mb_left))
{
    var gw_c = display_get_gui_width();
    var gh_c = display_get_gui_height();

    var pw_c = min(panel_width, gw_c);
    var gx_c = gw_c - pw_c;

    var card_h_c = max(40, min(95,
        (gh_c - card_start_y - 215 - 3 * card_gap) / 4
    ));

    // Position below all four tool upgrades
    var craft_y = card_start_y +
        4 * (card_h_c + card_gap);

    // Craft button position
    var bx1 = gw_c - 145;
    var by1 = craft_y + 106;
    var bx2 = gw_c - 20;
    var by2 = craft_y + 134;

    var mx = device_mouse_x_to_gui(0);
    var my = device_mouse_y_to_gui(0);

    if (point_in_rectangle(mx, my, bx1, by1, bx2, by2))
    {
        // Check recipe
        var enough = (
            inv_count("ore") >= 5 &&
            inv_count("vines") >= 5 &&
            inv_count("wood") >= 10 &&
            inv_count("stone") >= 10
        );

        if (!enough)
        {
            show_debug_message(
                "MEDKIT: Not enough crafting materials."
            );
        }
        else
        {
            // Ensure inventory has space for a medkit.
            // Consuming an entire material stack can
            // also free an inventory slot.
            var has_space = inventory_has_room("medkit", 1);

            if (!has_space)
            {
                for (var i = 0; i < array_length(global.inv_slots); i++)
                {
                    var s = global.inv_slots[i];

                    if (is_struct(s))
                    {
                        if (
                            (s.item == "ore" && s.count <= 5) ||
                            (s.item == "vines" && s.count <= 5) ||
                            (s.item == "wood" && s.count <= 10) ||
                            (s.item == "stone" && s.count <= 10)
                        )
                        {
                            has_space = true;
                            break;
                        }
                    }
                }
            }

            if (!has_space)
            {
                show_debug_message(
                    "MEDKIT: Inventory is full."
                );
            }
            else
            {
                // Spend the crafting materials
                inv_take("ore", 5);
                inv_take("vines", 5);
                inv_take("wood", 10);
                inv_take("stone", 10);

                // Create one Medkit
                var leftover = inventory_add("medkit", 1);

                if (leftover == 0)
                {
                    show_debug_message(
                        "MEDKIT CRAFTED SUCCESSFULLY!"
                    );
                }
                else
                {
                    // Safety: return materials if
                    // adding the Medkit failed
                    inventory_add("ore", 5);
                    inventory_add("vines", 5);
                    inventory_add("wood", 10);
                    inventory_add("stone", 10);

                    show_debug_message(
                        "MEDKIT: Could not add item."
                    );
                }
            }
        }
    }
}

