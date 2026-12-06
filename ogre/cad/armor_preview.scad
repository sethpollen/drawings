// Scale showcase on Heroscape hexes:
// Infantry (3x 11.6 mm cubes) -> Heavy Tank -> Missile Tank -> GEV -> Howitzer

include <dimensions.scad>
use <infantry_cube.scad>
use <infantry_facing_insert.scad>
use <heavy_tank.scad>
use <missile_tank.scad>
use <gev.scad>
use <howitzer.scad>

module mock_hex() {
    color([0.48, 0.56, 0.36])
        translate([0, 0, -3.5])
            linear_extrude(height = 3.5)
                hex2d(HEROSCAPE_HEX_FTF - 0.5);
}

spacing = 48.0;

// 0. 3x Infantry Squad Cubes (11.6 mm scale reference!)
inf_step = INF_CUBE_SIZE + 2.0;
translate([-2 * spacing, 0, 0]) {
    mock_hex();
    for (pt = [[-inf_step/2, -inf_step/2], [inf_step/2, -inf_step/2], [0, inf_step/2]]) {
        translate([pt[0], pt[1], 0]) {
            color([0.18, 0.38, 0.72]) infantry_cube();
            color([0.95, 0.95, 0.92])
                translate([0, 0, INF_CUBE_SIZE - INF_INSERT_DEPTH])
                    infantry_facing_insert();
        }
    }
}

// 1. Heavy Tank
translate([-1 * spacing, 0, 0]) {
    mock_hex();
    color([0.78, 0.20, 0.18]) heavy_tank();
}

// 2. Missile Tank
translate([0, 0, 0]) {
    mock_hex();
    color([0.18, 0.38, 0.72]) missile_tank();
}

// 3. GEV
translate([1 * spacing, 0, 0]) {
    mock_hex();
    color([0.78, 0.20, 0.18]) gev();
}

// 4. Howitzer
translate([2 * spacing, 0, 0]) {
    mock_hex();
    color([0.18, 0.38, 0.72]) howitzer();
}
