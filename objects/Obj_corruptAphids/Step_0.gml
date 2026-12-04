
// Follow the position received from the server

if (point_distance(x, y, target_x, target_y) > 100) {

    // Correct large position discrepancies immediately
    x = target_x;
    y = target_y;
}
else {

    // Smooth movement between network updates
    x = lerp(x, target_x, 0.35);
    y = lerp(y, target_y, 0.35);
}

// Smooth enemy rotation
if (object_index == Obj_corruptAphids
|| object_index == Obj_corruptMastiff) {

    image_angle += angle_difference(
        target_angle, image_angle
    ) * 0.35;
}

// Gungler enrage visuals
if (object_index == Obj_corruptGungler) {

    if (is_enraged) {
        image_blend = c_red;
    }
    else {
        image_blend = c_white;
    }
}
