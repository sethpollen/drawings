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
  
  hole_depth = 0.22;

  for (z = [-eps, depth-hole_depth+eps])
  translate([0, 0, z])
  linear_extrude(hole_depth)
  offset(-1.3)
  square([length-1.8, width], center=true);
}