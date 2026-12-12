length = 20.6;
side = 5.86;

// Depth of channel between heroscape hexes.
channel_depth = 1.6;

module profile_2d() {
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
}

module texture(groove_width) {
  for (a = [0, 180]) rotate([0, 0, a])
  for (z = [0:4]) translate([0, 0, 3 + 3.5*z])
  rotate([20, 20])
  cube([20, 20, groove_width], center=true);
}

module piece() {
  linear_extrude(length)
  offset(delta=-0.5)
  profile_2d();

  difference() {
    linear_extrude(length)
    offset(delta=-0.25)
    profile_2d();
    
    texture(0.35);
  }

  difference() {
    linear_extrude(length)
    profile_2d();
    
    texture(0.7);
  }
}

piece();