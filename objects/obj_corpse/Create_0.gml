// obj_player has no sprite (it draws avatar layers by hand), so object_get_sprite(obj_player)
// gave -1 and the corpse never drew. The corpse now draws the dead player's avatar layers instead.
image_speed = 0;
avatar_body = 0;   // set by obj_client when the corpse is created (message 44)
avatar_face = 0;
avatar_hair = 0;
label = "";
depth = -y;

net_pid = -1;
revive_progress = 0;
revive_helpers = 0;