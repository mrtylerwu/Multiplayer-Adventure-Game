
﻿// ========================================
// OBJ_REMOTE_PLAYER - DRAW EVENT
// ========================================

// Flash red when damaged
var tint = (hurt_timer > 0) ? c_red : c_white;

// Tyler's downed-player transparency
var remote_alpha = image_alpha;

if (instance_exists(obj_client))
{
    if (variable_instance_exists(obj_client, "corpses"))
    {
        if (ds_map_exists(obj_client.corpses, net_pid))
        {
            remote_alpha = 0.45;
        }
    }
}

// ========================================
// MAIN GAMEPLAY VIEW
// ========================================

if (view_current == 0)
{
    // Draw synchronized body
    draw_sprite_ext(
        spr_avatarBody, avatar_body,
        x, y,
        image_xscale, image_yscale,
        image_angle, tint, remote_alpha
    );

    // Draw synchronized face
    draw_sprite_ext(
        spr_avatarFace, avatar_face,
        x, y,
        image_xscale, image_yscale,
        image_angle, tint, remote_alpha
    );

    // Draw synchronized hair
    draw_sprite_ext(
        spr_avatarHair, avatar_hair,
        x, y,
        image_xscale, image_yscale,
        image_angle, tint, remote_alpha
    );

    // ========================================
    // PLAYER NAME TAG
    // ========================================

    var nm = player_name_for(net_pid);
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

    if (lock_has(net_pid))
    {
        draw_set_color(c_yellow);
        draw_text(tx, bbox_top - 55, "LOCKED IN");
    }

    // Restore drawing settings
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

// ========================================
// MINIMAP VIEW
// ========================================

else if (view_current == 1)
{
    // Teammate marker
    var mm_s = view_wport[1] /
        camera_get_view_width(view_camera[1]);

    draw_set_color(c_black);
    draw_circle(x, y, 5 / mm_s, false);

    draw_set_color(c_yellow);
    draw_circle(x, y, 3 / mm_s, false);

    draw_set_color(c_white);
}
