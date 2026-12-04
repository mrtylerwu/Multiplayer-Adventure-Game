image_blend = (hurt_timer > 0) ? c_red : c_white;

// obj_remote_player has no sprite, so draw_self() drew nothing.
// Draw the same three avatar layers obj_player draws, using this player's choices.
if (view_current != 1) {
    draw_sprite_ext(spr_avatarBody, avatar_body, x, y,
        image_xscale, image_yscale, image_angle, image_blend, image_alpha);
    draw_sprite_ext(spr_avatarFace, avatar_face, x, y,
        image_xscale, image_yscale, image_angle, image_blend, image_alpha);
    draw_sprite_ext(spr_avatarHair, avatar_hair, x, y,
        image_xscale, image_yscale, image_angle, image_blend, image_alpha);
}

image_blend = c_white;

if (view_current == 0) {
    // Name tag
    var nm = player_name_for(net_pid);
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
    // Minimap marker: yellow = teammates
    var mm_s = view_wport[1] / camera_get_view_width(view_camera[1]);

    draw_set_color(c_black);
    draw_circle(x, y, 5 / mm_s, false);

    draw_set_color(c_yellow);
    draw_circle(x, y, 3 / mm_s, false);

    draw_set_color(c_white);
}