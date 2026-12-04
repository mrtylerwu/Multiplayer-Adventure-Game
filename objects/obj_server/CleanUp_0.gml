if (ds_exists(player_upgrades, ds_type_map)) {
    ds_map_destroy(player_upgrades);
}
// Free fishing cast data
if (ds_exists(fishing_casts, ds_type_map))
{
    ds_map_destroy(fishing_casts);
}