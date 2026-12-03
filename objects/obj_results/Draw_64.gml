var s = 1;            // text size: 1 = normal, 0.8 = smaller, 0.7 = smaller still
var shift = 180;       // how far everything is moved down the screen (more = lower)

var gw = display_get_gui_width();
var gh = display_get_gui_height();

draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_color(c_white);
draw_text_transformed(gw / 2, 40 + shift, "ESCAPED!", 3 * s, 3 * s, 0);

if (!variable_global_exists("results")) {
    draw_text_transformed(gw / 2, 150 + shift, "No stats were recorded.", s, s, 0);
    draw_set_halign(fa_left);
    exit;
}

var res = global.results;
var table_w = 860;
var left = (gw - table_w) / 2;
var col = [0, 200, 340, 480, 600, 720];          // where each column starts, in pixels from the left of the table
var head = ["Player", "Contribution", "Totem pieces", "Deaths", "Revives", "Score"];
var line = 30 * s;                               // height of one row

var head_y = 150 + shift;
draw_set_halign(fa_left);
draw_set_color(make_colour_rgb(214, 178, 70));
for (var c = 0; c < 6; c++) draw_text_transformed(left + col[c], head_y, head[c], s, s, 0);
draw_set_color(c_white);
draw_line(left, head_y + 26 * s, left + table_w, head_y + 26 * s);

for (var i = 0; i < array_length(res.players); i++) {
    var p = res.players[i];
    var y0 = head_y + 40 * s + i * line;
    draw_text_transformed(left + col[0], y0, p.name, s, s, 0);
    draw_text_transformed(left + col[1], y0, string(p.contrib), s, s, 0);
    draw_text_transformed(left + col[2], y0, string(p.pieces), s, s, 0);
    draw_text_transformed(left + col[3], y0, string(p.deaths), s, s, 0);
    draw_text_transformed(left + col[4], y0, string(p.revives), s, s, 0);
    draw_text_transformed(left + col[5], y0, string(p.score), s, s, 0);
}

var ty = head_y + 40 * s + array_length(res.players) * line + 40;
draw_set_color(make_colour_rgb(214, 178, 70));
draw_text_transformed(left, ty, "The team", s, s, 0);
draw_set_color(c_white);
draw_text_transformed(left, ty + 28 * s, "Totem pieces retrieved:  " + string(res.pieces_got) + " / 3", s, s, 0);
draw_text_transformed(left, ty + 56 * s, "Totem assembled:  " + (res.assembled ? "Yes" : "No"), s, s, 0);
draw_text_transformed(left, ty + 84 * s, "Totem retrieved:  " + (res.retrieved ? "Yes" : "No"), s, s, 0);

draw_set_halign(fa_left);