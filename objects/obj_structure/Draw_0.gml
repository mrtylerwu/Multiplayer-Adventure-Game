if (sprite_index == -1) exit;

if (view_current == 1) {
    // the minimap shows a small marker, never the building itself
    if (map_visible) {
        var mm_s = view_wport[1] / camera_get_view_width(view_camera[1]);
        var mm_cy = y - sprite_height * 0.3;

        if (is_special && special_found) {
            // an objective base that has been found: a diamond (dimmer once it's complete)
            var mm_r = (completed ? 5 : 6.5) / mm_s;
            var mm_ro = mm_r + 1.5 / mm_s;
            draw_set_color(c_black);
            draw_triangle(x, mm_cy - mm_ro, x - mm_ro, mm_cy, x + mm_ro, mm_cy, false);
            draw_triangle(x, mm_cy + mm_ro, x - mm_ro, mm_cy, x + mm_ro, mm_cy, false);
            draw_set_color(completed ? make_colour_rgb(95, 75, 120) : make_colour_rgb(190, 90, 255));
            draw_triangle(x, mm_cy - mm_r, x - mm_r, mm_cy, x + mm_r, mm_cy, false);
            draw_triangle(x, mm_cy + mm_r, x - mm_r, mm_cy, x + mm_r, mm_cy, false);
        } else {
            // an ordinary base: a small square (smaller and greyed once it's complete)
            var mm_h = (completed ? map_size * 0.75 : map_size) / mm_s;
            var mm_o = 1 / mm_s;
            draw_set_color(c_black);
            draw_rectangle(x - mm_h - mm_o, mm_cy - mm_h - mm_o, x + mm_h + mm_o, mm_cy + mm_h + mm_o, false);
            draw_set_color(completed ? make_colour_rgb(85, 105, 85) : map_color);
            draw_rectangle(x - mm_h, mm_cy - mm_h, x + mm_h, mm_cy + mm_h, false);
        }
        draw_set_color(c_white);
    }
    exit;
}

draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, 0, c_white, fade_alpha);

// a small hint when you're close and pointing at it
if (near_me && hover_me && interact_text != "") {
    draw_set_halign(fa_center);
    draw_set_color(c_black);
    draw_text(x + 1, y - sprite_height - 17, interact_text);
    draw_set_color(c_white);
    draw_text(x, y - sprite_height - 18, interact_text);
    draw_set_halign(fa_left);
}