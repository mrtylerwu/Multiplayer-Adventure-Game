// Draw the enemy sprite
draw_self();

// Health bar dimensions
var bar_width = 40;
var bar_height = 5;

// Health percentage
var health_percent = total_health / max_health;

// Position above enemy
var bar_x = x - bar_width / 2;
var bar_y = y - sprite_get_height(sprite_index) / 2 - 10;

// Draw background (red)
draw_set_color(c_red);
draw_rectangle(bar_x, bar_y, bar_x + bar_width, bar_y + bar_height, false);

// Draw remaining health (green)
draw_set_color(c_lime);
draw_rectangle(bar_x, bar_y, bar_x + bar_width * health_percent, bar_y + bar_height, false);

// Reset drawing color
draw_set_color(c_white);