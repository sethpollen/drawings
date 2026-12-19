length = 21.1;
width = 5.7;
depth = 1.7;

eps = 0.001;

difference() {
  hull() {
    linear_extrude(depth)
    square([length-1.8, width], center=true);
    
    translate([0, 0, depth/2])
    linear_extrude(eps)
    square([length, width], center=true);
  }

  for (z = [-eps, depth-0.2+eps])
  translate([0, 0, z])
  linear_extrude(0.2)
  offset(-1)
  square([length-1.8, width], center=true);
}