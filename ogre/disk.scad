diam = 32.1;
wall = 1;
slack = 0.15;
z_layers = 12;
l = 0.2;
$fn = 90;

module stripes_2d() {
  w = 3.8;
  
  for (a = [-2:2])
  translate([0, (a+0.5)*2*(w-slack)])
  square([40, w-2*slack], center=true);
}

module black() {
  linear_extrude(6*l)
  circle(d=diam);

  linear_extrude(8*l)
  circle(d=diam-2*wall-2*slack);

  linear_extrude(12*l)
  intersection() {
    circle(d=diam-2*wall-2*slack);
    stripes_2d();
  }
}

module yellow() {
  translate([0, 0, 6*l])
  linear_extrude(6*l)
  difference() {
    circle(d=diam);
    circle(d=diam-2*wall);
  }
  
  translate([0, 0, 8*l])
  linear_extrude(4*l)
  difference() {
    circle(d=diam);
    offset(slack)
    stripes_2d();
  }
}

black();