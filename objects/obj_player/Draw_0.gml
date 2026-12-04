
﻿// ========================================
// OBJ_PLAYER - DRAW EVENT
// ========================================

// Player flashes red when damaged
var tint = (hurt_timer > 0) ? c_red : c_white;

// Downed players become transparent
var player_alpha = is_down ? 0.45 : 1;

// ========================================
// MAIN GAMEPLAY VIEW
// ========================================

if (view_current == 0)
{
    // Get customized appearance
    var body_frame = variable_global_exists("avatar_color_id")
        ? global.avatar_color_id : 0;

    var face_frame = variable_global_exists("avatar_face_id")
        ? global.avatar_face_id : 0;

    var hair_frame = variable_global_exists("avatar_hair_id")
        ? global.avatar_hair_id : 0;

    // Draw body
    draw_sprite_ext(
        spr_avatarBody, body_frame,
        x, y,
        image_xscale, image_yscale,
        image_angle, tint, player_alpha
    );

    // Draw face
    draw_sprite_ext(
        spr_avatarFace, face_frame,
        x, y,
        image_xscale, image_yscale,
        image_angle, tint, player_alpha
    );

    // Draw hair
    draw_sprite_ext(
        spr_avatarHair, hair_frame,
        x, y,
        image_xscale, image_yscale,
        image_angle, tint, player_alpha
    );

    // ========================================
    // PLAYER NAME TAG
    // ========================================

    var nm = my_player_name();
    var tx = (bbox_left + bbox_right) / 2;
    var ty = bbox_top - 35;

    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);

    // Name shadow
    draw_set_color(c_black);
    draw_text(tx + 1, ty + 1, nm);

    // Player name
    draw_set_color(c_white);
    draw_text(tx, ty, nm);

    // ========================================
    // LOCKED IN STATUS (TYLER'S FEATURE)
    // ========================================

    if (variable_global_exists("locked_in"))
    {
        if (global.locked_in)
        {
            draw_set_color(c_yellow);
            draw_text(tx, bbox_top - 55, "LOCKED IN");
        }
    }

    // Reset drawing settings
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

// ========================================
// MINIMAP VIEW
// ========================================

else if (view_current == 1)
{
    // Draw original minimap player sprite
    draw_self();

    // Minimap marker
    var mm_s = view_wport[1] /
        camera_get_view_width(view_camera[1]);

    // Black outline
    draw_set_color(c_black);
    draw_circle(x, y, 5 / mm_s, false);

    // Green center
    draw_set_color(c_lime);
    draw_circle(x, y, 3 / mm_s, false);

    // Reset
    draw_set_color(c_white);
}

// Restore sprite drawing properties
image_blend = c_white;
image_alpha = 1;
