// Create
// movement
move_speed = 3.5;           // normal walking speed
a_speed = 4.5;              // sprint speed
current_speed = move_speed;
can_move = true;
//staminaBar = 100;

sent_start = false;
sent_avatar = false;   // avatar look is sent to the server once on the first frame

// water
in_water = false;
water_walk_speed = 1.5;   // walking in water
water_run_speed  = 2.0;   // running in water

// keeps the player inside the map
edge_margin = CELL * 1.5;

// used to send your position only when it changes
last_x = x;
last_y = y;


// Step, replacing the send block
if ((x != last_x || y != last_y) && instance_exists(obj_client)) {
    // ...send code...
    last_x = x;
    last_y = y;
}

damage_cooldown = 1.5; // Seconds of protection
damage_timer = 0;
// health
//health = 100;
hp_max = 100;
hp = hp_max;
last_hp = -1;      // forces one send on the first frame
hurt_timer = 0;   // red flash when hit

// stamina
stamina_max = 100;
staminaBar = stamina_max;
stamina_drain = 0.175;           // per frame while sprinting: about 8 seconds from full
stamina_regen_idle = 0.125;      // per frame while standing still: refills in about 3 seconds
stamina_regen_moving = 0.05;    // per frame while walking: about 17 seconds
stamina_recover = 20;          // after running out, this much must come back before you can sprint again
exhausted = false;

dbg_special_i = -1;

// the secret boosts from completed bases
boost_speed_per_base = 0.02;      // +2% speed for every completed base (all 9 count)
boost_regen_per_base = 0.02;      // +2% faster stamina recovery for every completed base
boost_drain_per_base = 0.05;      // 5% slower stamina drain for every completed ordinary base...
boost_drain_max_bases = 3;        // ...for up to 3 of them (so 15% at most)
regen_table = [0, 0, 0, 0, 30, 20, 10];   // seconds per point of health, by how many ordinary bases are done (0 = no regeneration)
regen_clock = 0;

// extraction
is_down = false;                  // at 0 health you are a ghost
death_x = 0;       // where the imprint is
death_y = 0;

// ---- STARTER BASE SPAWN PROTECTION ----

var spawn_clear = true;

// Check whether the player spawned inside the starter base
if (place_meeting(x, y, obj_base_start)) {
    spawn_clear = false;
}

// Search for a nearby safe position
if (!spawn_clear) {
    var found_spawn = false;

    for (var radius = 16; radius <= 512 && !found_spawn; radius += 16) {
        for (var angle = 0; angle < 360; angle += 15) {

            var test_x = x + lengthdir_x(radius, angle);
            var test_y = y + lengthdir_y(radius, angle);

            if (!place_meeting(test_x, test_y, obj_base_start)
                && !place_meeting(test_x, test_y, obj_resource)
                && test_x > 0 && test_x < room_width
                && test_y > 0 && test_y < room_height) {

                x = test_x;
                y = test_y;
                found_spawn = true;
                break;
            }
        }
    }
}
