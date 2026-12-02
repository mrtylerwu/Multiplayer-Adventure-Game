// Draw GUI
draw_set_color(c_white);
draw_text(20, 350, "LOBBY");
draw_text(20, 400, "F1 = host   F2 = join   Enter = start (host only)   Tab = switch box");

if (!instance_exists(obj_client)) {
    var blink = ((current_time div 500) mod 2 == 0) ? "|" : "";

    draw_set_color(field == 0 ? c_yellow : c_white);
    draw_text(20, 420, "Your name");
    draw_rectangle(20, 442, 320, 472, true);
    draw_text(28, 449, name_text + (field == 0 ? blink : ""));

    draw_set_color(field == 1 ? c_yellow : c_white);
    draw_text(20, 490, "Host IP to join");
    draw_rectangle(20, 540, 320, 570, true);
    draw_text(28, 547, ip_text + (field == 1 ? blink : ""));

    draw_set_color(c_white);
} else {
    var st = obj_client.connected;
    var txt = "connecting...";
    if (st == 1) txt = "connected";
    if (st == 0) txt = "connection failed";
    draw_text(20, 280, "Status: " + txt);
    draw_text(20, 310, "Players:");
    for (var i = 0; i < array_length(obj_client.lobby); i++) {
        draw_text(40, 150 + i * 24, obj_client.lobby[i].name);
    }
}
draw_set_color(c_white);
draw_text(750, 300, "Character preview  [F3 to change color]");

var px = 850;
var py = 445;
var sc = 2.5;
var panel_half = (64*sc)/2+14;
// Backdrop behind the character preview
draw_set_color(make_color_rgb(82, 99, 122));
draw_rectangle(px - panel_half, py - panel_half, px + panel_half, py + panel_half, false);

// Reset the draw color for the rest of the lobby UI
draw_set_color(c_white);

var face_frame = 0; // Happy
var hair_frame = 1; // Bangs

// Body first, tinted
draw_sprite_ext(spr_avatarBody, global.avatar_color_id,
    px, py, sc, sc, 0, c_white, 1);

// Face and hair on top. c_white leaves their original colors unchanged.
draw_sprite_ext(spr_avatarFace, global.avatar_face_id,
    px, py, sc, sc, 0, c_white, 1);

draw_sprite_ext(spr_avatarHair, global.avatar_hair_id,
    px, py, sc, sc, 0, c_white, 1);

draw_set_color(c_white);
draw_text(750, 570, "F4: Change Face   |   F5: Change Hair");

resources_init();
