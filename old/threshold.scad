width = 12.5;
length = 917.6;

eps = 0.001;

module slat(w, delta_h) {
  hull() {
    cube([w, eps, 9 + delta_h]);
    
    translate([0, length])
    cube([w, eps, 8 + delta_h]);
  }
}

module piece(begin=0, end=length) {
  translate([0, -begin])
  intersection() {
    union() {
      slat(width, -0.2);
      slat(width - 6.7, 1);
            
      for (x = [0:6])
      translate([width-0.6-x, 0])
      slat(0.6, 0);
    }
    
    translate([-500, begin])
    cube([1000, end-begin, 1000]);
  }
}

module print() {
  segment = length/4;
  
  for (i = [0:3])
  translate([i*(width+1.2), 0])
  difference() {
    piece(segment*i, segment*(i+1));
    
    translate([width*0.3, 1, 1.3])
    rotate([90, 0])
    linear_extrude(20)
    offset(0.2)
    text(str(i+1), size=5.4);
  }
}

print();