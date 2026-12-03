menu_open = false;

// Upgrade levels
// 0 = Sword
// 1 = Axe
// 2 = Pickaxe
// 3 = Fishing Rod
global.upgrade_levels = [0, 0, 0, 0];

max_level = 5;
base_cost = 2;

// UI settings
panel_width = 350;
card_height = 100;
card_gap = 12;
card_start_y = 125;

upgrade_names = [
    "Sword Damage",
    "Axe Power",
    "Pickaxe Power",
    "Fishing Rod"
];

// Cost increases with each upgrade
get_cost = function(_index) {
    return base_cost + global.upgrade_levels[_index] * 2;
};