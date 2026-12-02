solid = true;               // the footprint blocks the player
fade_alpha = 1;
can_fade = true;
near_me = false;
hover_me = false;
interact_range = 160;       // how close you must be to use it, in pixels
interact_text = "";         // a hint shown when you can use it
map_visible = true;         // shown on the minimap?
map_color = c_white;        // its marker color on the minimap
map_size = 3.5;             // marker size on the minimap, in minimap pixels
is_special = false;         // objective bases are special
special_found = false;      // true once a player has gotten close
hidden_until_found = false; // true = off the minimap until a player gets close
reveal_range = 900;         // how close a player has to get to find it, in pixels
has_task = false;           // true for the nine bases with a task screen
base_id = -1;               // the number the server knows this base by
kind = "";                  // "small", "medium" or "large"
completed = false;          // true once the base's task is done
depth = -y;                 // lower on screen = drawn in front