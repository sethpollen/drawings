length = 21.1;
width = 5.7;
depth = 1.6;

eps = 0.001;

module piece_2d() {
  difference() {
    square([26.2, width], center=true);
    
    for (a = [-1, 1], b = [-1, 1])
    scale([a, b])
    translate([13.1, 0])
    rotate([0, 0, 30])
    square(10);
  }
}

module piece() {
  linear_extrude(depth)
  piece_2d();
}

piece();