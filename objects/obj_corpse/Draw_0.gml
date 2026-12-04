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
// the imprint: the player's avatar lying down, dark and see-through
var corpse_col = make_colour_rgb(60, 60, 70);
draw_sprite_ext(spr_avatarBody, avatar_body, x, y, 1, 1, 90, corpse_col, 0.7);
draw_sprite_ext(spr_avatarFace, avatar_face, x, y, 1, 1, 90, corpse_col, 0.7);
draw_sprite_ext(spr_avatarHair, avatar_hair, x, y, 1, 1, 90, corpse_col, 0.7);

draw_set_halign(fa_center);
draw_set_color(c_black);
draw_text(x + 1, y + 7, label);
// ---- REVIVAL BAR ----
if (revive_helpers > 0) {

    var bar_w = 100;
    var bar_h = 10;

    var bar_x = x - bar_w / 2;
    var bar_y = y - 35;

    var progress = clamp(revive_progress / 20, 0, 1);

    // Background
    draw_set_color(make_colour_rgb(25, 25, 25));
    draw_rectangle(
        bar_x - 2,
        bar_y - 2,
        bar_x + bar_w + 2,
        bar_y + bar_h + 2,
        false
    );

    // Progress
    draw_set_color(make_colour_rgb(55, 200, 100));

    if (progress > 0) {
        draw_rectangle(
            bar_x,
            bar_y,
            bar_x + bar_w * progress,
            bar_y + bar_h,
            false
        );
    }

    // Label
    draw_set_halign(fa_center);
    draw_set_color(c_white);
    draw_text(x, bar_y - 18, "Reviving...");
    draw_set_halign(fa_left);

    draw_set_color(c_white);
}
draw_set_color(c_white);
draw_text(x, y + 6, label);
draw_set_halign(fa_left);