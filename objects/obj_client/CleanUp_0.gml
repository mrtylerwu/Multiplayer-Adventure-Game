if (variable_instance_exists(id, "remote_looks")) {
    if (ds_exists(remote_looks, ds_type_map)) {
        ds_map_destroy(remote_looks);
    }
}