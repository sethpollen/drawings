// TODO: gold print had length = 26.2
length = 25.6;

width = 5.7;
depth = 1.4;

eps = 0.001;

module piece_2d() {
  difference() {
    square([length, width], center=true);
    
    for (a = [-1, 1], b = [-1, 1])
    scale([a, b])
    translate([length/2, 0])
    rotate([0, 0, 30])
    square(10);
  }
}

module piece() {
  linear_extrude(depth)
  piece_2d();
}

piece();