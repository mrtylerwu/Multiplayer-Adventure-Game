
if (!menu_open) exit;

var gw = display_get_gui_width();
var gh = display_get_gui_height();

var pw = min(panel_width, gw);
var gx = gw - pw;

var card_h = max(40, min(95,
    (gh - card_start_y - 215 - 3 * card_gap) / 4
));

// Main panel
draw_set_alpha(0.96);
draw_set_color(make_color_rgb(20, 27, 42));

draw_rectangle(
    gx, 0, gw, gh, false
);

draw_set_alpha(1);

// Title
draw_set_color(c_white);
draw_text(gx + 20, 25, "TOOL UPGRADES");

// Display real Ore quantity
var ore = inv_count("ore");

draw_set_color(c_aqua);
draw_text(
    gx + 20, 70,
    "Ore: " + string(ore)
);

// Display Ore icon
draw_item_icon("ore", gw - 45, 80, 32, 1);

// Draw upgrade cards
for (var i = 0; i < 4; i++) {

    var cy = card_start_y +
        i * (card_h + card_gap);

    var level = global.upgrade_levels[i];
    var cost = get_cost(i);

    // Card background
    draw_set_color(make_color_rgb(40, 50, 70));

    draw_rectangle(
        gx + 15, cy,
        gw - 15, cy + card_h,
        false
    );

    // Tool name
    draw_set_color(c_white);

    draw_text(
        gx + 25,
        cy + 9,
        upgrade_names[i]
    );

    // Upgrade level
    draw_text(
        gx + 25,
        cy + card_h - 29,
        "Level " + string(level) +
        "/" + string(max_level)
    );

    // Purchase button
    var bx1 = gw - min(135, pw * 0.42);
    var by1 = cy + card_h - 32;
    var bx2 = gw - 20;
    var by2 = cy + card_h - 6;

    if (level >= max_level) {
        draw_set_color(c_gray);
    }
    else if (ore >= cost) {
        draw_set_color(c_green);
    }
    else {
        draw_set_color(c_red);
    }

    draw_rectangle(
        bx1, by1,
        bx2, by2,
        false
    );

    draw_set_color(c_white);

    if (level >= max_level) {
        draw_text(
            bx1 + 12,
            by1 + 5,
            "MAX"
        );
    }
    else {
        draw_text(
            bx1 + 8,
            by1 + 5,
            "Buy: " + string(cost)
        );
    }
}

// Bottom instruction
draw_set_color(c_white);

draw_text(
    gx + 20,
    gh - 35,
    "TAB - Close"
);

// Reset draw settings
draw_set_alpha(1);
draw_set_color(c_white);


// ========================================
// MEDKIT CRAFTING CARD
// ========================================

// Note: Draw GUI already exits when
// menu_open is false.

var craft_card_h = max(40, min(95,
    (gh - card_start_y - 215 - 3 * card_gap) / 4
));

var craft_y = card_start_y +
    4 * (craft_card_h + card_gap);

// Card background
draw_set_color(make_color_rgb(40, 50, 70));

draw_rectangle(
    gx + 15,
    craft_y,
    gw - 15,
    craft_y + 145,
    false
);

// Title
draw_set_color(c_yellow);
draw_text(gx + 25, craft_y + 10, "CRAFT MEDKIT");

// Show Medkit icon
draw_item_icon("medkit", gw - 43, craft_y + 23, 30, 1);

// Show requirements and inventory quantities
draw_set_color(c_white);

draw_text(
    gx + 25, craft_y + 38,
    "Ore: " + string(inv_count("ore")) + "/5"
);

draw_text(
    gx + 170, craft_y + 38,
    "Vines: " + string(inv_count("vines")) + "/5"
);

draw_text(
    gx + 25, craft_y + 61,
    "Wood: " + string(inv_count("wood")) + "/10"
);

draw_text(
    gx + 170, craft_y + 61,
    "Stone: " + string(inv_count("stone")) + "/10"
);

// Check crafting materials
var can_craft = (
    inv_count("ore") >= 5 &&
    inv_count("vines") >= 5 &&
    inv_count("wood") >= 10 &&
    inv_count("stone") >= 10
);

draw_set_color(can_craft ? c_lime : c_red);

draw_text(
    gx + 25,
    craft_y + 86,
    can_craft ? "READY TO CRAFT" : "MISSING MATERIALS"
);

// Craft button
var bx1 = gw - 145;
var by1 = craft_y + 106;
var bx2 = gw - 20;
var by2 = craft_y + 134;

draw_set_color(
    can_craft ? c_green : c_gray
);

draw_rectangle(
    bx1, by1,
    bx2, by2,
    false
);

draw_set_color(c_white);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_text(
    (bx1 + bx2) / 2,
    (by1 + by2) / 2,
    "CRAFT"
);

// Reset drawing settings
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
