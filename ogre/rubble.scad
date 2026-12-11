length = 22;
side = 6;
$fn = 40;

linear_extrude(length)
hull()
for (a = [0, 120, 240])
rotate([0, 0, a])
translate([side/sqrt(3), 0])
square(0.0001, center=true);