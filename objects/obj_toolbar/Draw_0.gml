// =====================================
// FISHING LINE AND BOBBER
// =====================================

if (view_current == 0 &&
    instance_exists(obj_client) &&
    instance_exists(obj_player))
{
    if (obj_client.fishing_casting)
    {
        var bob_x = obj_client.fishing_x;
        var bob_y = obj_client.fishing_y;

        // Fishing line from player to water
        draw_set_color(c_white);

        draw_line_width(
            obj_player.x,
            obj_player.y,
            bob_x,
            bob_y,
            2
        );

        // Small dark shadow on water
        draw_set_color(c_black);
        draw_circle(bob_x, bob_y + 3, 7, false);

        // Red and white fishing bobber
        draw_set_color(c_red);
        draw_circle(bob_x, bob_y, 6, false);

        draw_set_color(c_white);
        draw_circle(bob_x, bob_y - 3, 3, false);

        draw_set_color(c_white);
    }
}