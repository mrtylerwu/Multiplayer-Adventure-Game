// the game ends when every player has locked in at the extraction zone
if (game_won) exit;

extract_timer++;
if (extract_timer < 10) exit;       // checks about 6 times a second
extract_timer = 0;

var need = 0;
var have = 0;
for (var i = 0; i < ds_list_size(clients); i++) {
    var st = server_stats(clients[| i]);
    if (st.down && !DOWNED_MUST_LOCK_IN) continue;      // ghosts don't get a say, if you've set it that way
    need++;
    if (st.locked) have++;
}
if (need > 0 && have == need) server_end_game();

server_check_all_down();
server_process_revivals();