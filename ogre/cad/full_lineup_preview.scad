// Full Original-Game OGRE Lineup on Heroscape Hexes!
// Back row: The OGRE (squat, hulking MechWarrior juggernaut)
// Front row: Infantry (3x 10.8 mm cubes), Heavy Tank, Missile Tank, GEV, Howitzer, Command Post

include <dimensions.scad>
use <infantry_cube.scad>
use <infantry_facing_insert.scad>
use <heavy_tank.scad>
use <missile_tank.scad>
use <gev.scad>
use <howitzer.scad>
use <command_post.scad>
use <ogre.scad>

module mock_hex(col = [0.48, 0.56, 0.36]) {
    color(col)
        translate([0, 0, -3.5])
            linear_extrude(height = 3.5)
                hex2d(HEROSCAPE_HEX_FTF - 0.5);
}

spacing = 48.0;

// --- FRONT ROW: DEFENDING FORCE ---
inf_step = INF_CUBE_SIZE + 2.0;
translate([-2.5 * spacing, -26, 0]) {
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

translate([-1.5 * spacing, -26, 0]) {
    mock_hex();
    color([0.18, 0.38, 0.72]) heavy_tank();
}

translate([-0.5 * spacing, -26, 0]) {
    mock_hex();
    color([0.18, 0.38, 0.72]) missile_tank();
}

translate([0.5 * spacing, -26, 0]) {
    mock_hex();
    color([0.18, 0.38, 0.72]) gev();
}

translate([1.5 * spacing, -26, 0]) {
    mock_hex();
    color([0.18, 0.38, 0.72]) howitzer();
}

translate([2.5 * spacing, -26, 0]) {
    mock_hex();
    color([0.24, 0.48, 0.78]) command_post();
}

// --- BACK ROW: THE OGRE (Center-stage facing the Defenders!) ---
translate([0, 32, 0]) {
    mock_hex([0.58, 0.42, 0.32]);
    rotate([0, 0, 180])
        color([0.78, 0.18, 0.16]) ogre_mk5();
}
