// Scale showcase on Heroscape hexes:
// Infantry (3x infantry bots) -> Heavy Tank -> Missile Tank -> GEV -> Howitzer

include <dimensions.scad>
use <infantry_bot.scad>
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

// 0. 3x Infantry Bots (scale reference inside one Heroscape hex)
translate([-2 * spacing, 0, 0]) {
    mock_hex();
    for (pt = [[-7.4, -6.8], [7.4, -6.8], [0, 7.0]]) {
        translate([pt[0], pt[1], 0])
            color([0.18, 0.38, 0.72]) infantry_bot();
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
