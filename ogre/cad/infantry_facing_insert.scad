// Contrasting-Color PLA Facing Insert for 10.0 mm Infantry Cube
// Prints flat on the bed (2.0 mm thick) and glues flush into the cube's top chevron pocket.

include <dimensions.scad>

module infantry_facing_insert() {
    h = INF_INSERT_DEPTH + INF_INSERT_PROUD;
    union() {
        linear_extrude(height = 0.25)
            chevron_2d(w = INF_CHEV_W, l = INF_CHEV_L, arm_dy = INF_CHEV_ARM, inset = INF_INSERT_CLEAR + 0.16);
        translate([0, 0, 0.24])
            linear_extrude(height = h - 0.24)
                chevron_2d(w = INF_CHEV_W, l = INF_CHEV_L, arm_dy = INF_CHEV_ARM, inset = INF_INSERT_CLEAR);
    }
}

infantry_facing_insert();
