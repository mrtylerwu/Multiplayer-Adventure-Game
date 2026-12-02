image_blend = (hurt_timer > 0) ? c_red : c_white;
draw_self();
if (view_current == 1) {
    // Keep the original player drawing on the minimap.
    draw_self();
} else {
    // Use frame 0 if you run rm_game directly without visiting the lobby.
    var body_frame = variable_global_exists("avatar_color_id")
        ? global.avatar_color_id : 0;

    var face_frame = variable_global_exists("avatar_face_id")
        ? global.avatar_face_id : 0;

    var hair_frame = variable_global_exists("avatar_hair_id")
        ? global.avatar_hair_id : 0;

    // Body first, then face, then hair.
    draw_sprite_ext(spr_avatarBody, body_frame, x, y,
        image_xscale, image_yscale, image_angle, c_white, image_alpha);

    draw_sprite_ext(spr_avatarFace, face_frame, x, y,
        image_xscale, image_yscale, image_angle, c_white, image_alpha);

    draw_sprite_ext(spr_avatarHair, hair_frame, x, y,
        image_xscale, image_yscale, image_angle, c_white, image_alpha);
}
image_blend = c_white;

if (view_current == 0) {
    // name tag
    var nm = my_player_name();
    var tx = (bbox_left + bbox_right) / 2;
    draw_set_halign(fa_center);
    draw_set_color(c_black);
    draw_text(tx + 1, bbox_top - 19, nm);
    draw_set_color(c_white);
    draw_text(tx, bbox_top - 20, nm);
    draw_set_halign(fa_left);
} else if (view_current == 1) {
    // minimap marker: lime = you
    var mm_s = view_wport[1] / camera_get_view_width(view_camera[1]);
    draw_set_color(c_black);
    draw_circle(x, y, 5 / mm_s, false);
    draw_set_color(c_lime);
    draw_circle(x, y, 3 / mm_s, false);
    draw_set_color(c_white);
}