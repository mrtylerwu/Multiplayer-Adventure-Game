image_blend = (hurt_timer > 0) ? c_red : c_white;

if (view_current == 1) {
    // Keep original player drawing on the minimap.
    draw_self();
} else {
    var body_frame = variable_global_exists("avatar_color_id")
        ? global.avatar_color_id : 0;

    var face_frame = variable_global_exists("avatar_face_id")
        ? global.avatar_face_id : 0;

    var hair_frame = variable_global_exists("avatar_hair_id")
        ? global.avatar_hair_id : 0;

    // Body
    draw_sprite_ext(spr_avatarBody, body_frame, x, y,
        image_xscale, image_yscale, image_angle,
        image_blend, image_alpha);

    // Face
    draw_sprite_ext(spr_avatarFace, face_frame, x, y,
        image_xscale, image_yscale, image_angle,
        image_blend, image_alpha);

    // Hair
    draw_sprite_ext(spr_avatarHair, hair_frame, x, y,
        image_xscale, image_yscale, image_angle,
        image_blend, image_alpha);
}

image_blend = c_white;

if (view_current == 0) {
    // Name tag
    var nm = my_player_name();
    var tx = (bbox_left + bbox_right) / 2;
    var ty = bbox_top - 35;

    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);

    // Text shadow
    draw_set_color(c_black);
    draw_text(tx + 1, ty + 1, nm);

    // Name text
    draw_set_color(c_white);
    draw_text(tx, ty, nm);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

} else if (view_current == 1) {
    // Minimap marker: lime = you
    var mm_s = view_wport[1] / camera_get_view_width(view_camera[1]);

    draw_set_color(c_black);
    draw_circle(x, y, 5 / mm_s, false);

    draw_set_color(c_lime);
    draw_circle(x, y, 3 / mm_s, false);

    draw_set_color(c_white);
}