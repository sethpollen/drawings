// Full Original-Game OGRE Lineup on Heroscape Hexes!
// Back row: The OGRE (squat, hulking MechWarrior juggernaut)
// Front row: Infantry (3x infantry bots), Heavy Tank, Missile Tank, GEV, Howitzer, Command Post

include <dimensions.scad>
use <infantry_bot.scad>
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
translate([-2.5 * spacing, -26, 0]) {
    mock_hex();
    for (pt = [[-7.4, -6.8], [7.4, -6.8], [0, 7.0]]) {
        translate([pt[0], pt[1], 0])
            color([0.18, 0.38, 0.72]) infantry_bot();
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
