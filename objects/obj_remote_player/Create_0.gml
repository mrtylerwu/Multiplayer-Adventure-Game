// Create
target_x = x;
target_y = y;
net_pid = -1;      // which player this is
hp = 100;
hp_max = 100;
hurt_timer = 0;

// this object has no sprite, so give it the same collision box as obj_player
// (keeps the name tag height, depth sorting and hit checks right)
mask_index = spr_avatarBody;

// avatar look; the real values arrive from the server (message 46)
avatar_body = 0;
avatar_face = 0;
avatar_hair = 0;