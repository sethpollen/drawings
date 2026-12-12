length = 20.6;
side = 5.9;

// Depth of channel between heroscape hexes.
channel_depth = 1.6;

linear_extrude(length)
difference() {
  hull()
  for (a = [0, 120, 240]) rotate([0, 0, a])
  translate([(side+channel_depth*sqrt(3)*2)/sqrt(3), 0])
  square(0.0001, center=true);

  for (a = [0, 120, 240]) rotate([0, 0, a])
  for (b = [-1, 1]) scale([1, b])
  translate([side*(1/sqrt(3) - sqrt(3)/2) - 10, side/2])
  square(10);
}
