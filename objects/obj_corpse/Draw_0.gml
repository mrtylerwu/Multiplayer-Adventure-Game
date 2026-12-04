if (view_current == 1) {
    // minimap: a small red dot
    var mm_s = view_wport[1] / camera_get_view_width(view_camera[1]);
    draw_set_color(c_black);
    draw_circle(x, y, 5 / mm_s, false);
    draw_set_color(c_red);
    draw_circle(x, y, 3.5 / mm_s, false);
    draw_set_color(c_white);
    exit;
}
if (sprite_index == -1) exit;

// the imprint: the player's sprite lying down, dark and see-through
draw_sprite_ext(sprite_index, 0, x, y, 1, 1, 90, make_colour_rgb(60, 60, 70), 0.7);

draw_set_halign(fa_center);
draw_set_color(c_black);
draw_text(x + 1, y + 7, label);
draw_set_color(c_white);
draw_text(x, y + 6, label);
draw_set_halign(fa_left);