width = 241.2;
height = 58;

// TODO: increase this
slot_slack = 2.4;

power_tile = [80, 112] + [slot_slack, slot_slack];
item_tile = [48, 68] + [slot_slack, slot_slack];
item_tile_stack = 23.4;
scroll_tile = [27, 42] + [slot_slack, slot_slack];
scroll_tile_stack = 19.4;
card = [67, 93] + [slot_slack, slot_slack];
thumb_hole_d = 42;
wall = 3.8;

module pentagon_2d() {
  roundoff = 5;
  
  offset(r=roundoff)
  offset(delta=-roundoff)
  scale(188.5 * [1, 1])
  translate([0.44721, 0])
  circle(r=0.55279, $fn=5);
}

module exterior_2d(inset=0) {
  roundoff = 5;
  
  hull()
  for (x = [roundoff+inset, width-roundoff-inset], y = [roundoff+inset, width-roundoff-inset])
  translate([x, y])
  circle(r=roundoff, $fn=12);
}

// A rectangular cavity, with a thumb hole.
module slot(dims, rim=12) {
  roundoff = 5;
  
  linear_extrude(height) {
    square(dims);
    
    // Fillet.
    translate([0, dims.y/2])
    for (a = [-1, 1])
    scale([1, a])
    translate([0, 0.9])
    difference() {
      translate([0, -thumb_hole_d/2])
      square(2*roundoff, center=true);
      
      translate([-roundoff, -thumb_hole_d/2-roundoff])
      circle(roundoff, $fn=20);
    }
  }
  
  translate([0, 0, -height])
  linear_extrude(height*3) {
    offset(r=roundoff)
    offset(delta=-rim-roundoff)
    square(dims);
    
    hull()
    for (x = [0, dims.x/2])
    translate([x, dims.y/2])
    circle(d=thumb_hole_d);
    
    // Fillet.
    translate([0, dims.y/2])
    for (a = [-1, 1])
    scale([1, a])
    difference() {
      translate([rim, -thumb_hole_d/2])
      square(2*roundoff, center=true);
      
      translate([rim-roundoff, -thumb_hole_d/2-roundoff])
      circle(roundoff, $fn=20);
    }
  }
}

module scroll_tile_slot_2d() {
  square([scroll_tile_stack, scroll_tile.y]);
}

module item_tile_slot_2d() {
  square([item_tile_stack, item_tile.y]);
}

module piece1() {
  power_tile_wall = [20, 28];
  slot_floor = 2.8;

  difference() {
    hull() {
      chamfer = 6;
      
      linear_extrude(1)
      exterior_2d(inset=2.5);
      
      translate([0, 0, chamfer])
      linear_extrude(height-chamfer)
      exterior_2d();
    }
    
    // Pentagon.
    translate([0, 0, height-36])
    linear_extrude(height)
    translate([wall, 102+wall])
    pentagon_2d();

    // Card slot.
    translate([width-wall-card.x, width-wall-card.y, slot_floor+2.4])
    slot(card);
    
    // Power tile slot.
    translate([power_tile_wall.x, width-power_tile_wall.y, slot_floor])
    rotate([0, 0, -90])
    slot(power_tile);

    // Card slots.
    translate([5, power_tile_wall.y-5, slot_floor]) {
      translate([100, 0])
      slot(card);
      
      translate([84, 0])
      scale([-1, 1])
      slot(card);
      
      translate([93, card.y/2, -20])
      linear_extrude(100)
      square(thumb_hole_d, center=true);
    }
        
    // Scroll tile slot.
    translate([
      width - scroll_tile_stack - wall - 13,
      wall + item_tile.y + (width-2*wall-card.y-item_tile.y-scroll_tile.y)/2,
      height - scroll_tile.x - 2]
    ) {
      linear_extrude(height)
      scroll_tile_slot_2d();
      
      translate([0, 0, scroll_tile.x*0.62])
      linear_extrude(height)
      for (x = [-12, 12])
      translate([x, 0])
      scroll_tile_slot_2d();
    }     
   
    // Item tile slot.
    translate([
      width - item_tile_stack - wall - 13,
      wall,
      height - item_tile.x - 2]
    ) {
      linear_extrude(height)
      item_tile_slot_2d();
      
      translate([0, 0, item_tile.x*0.62])
      linear_extrude(height)
      for (x = [-12, 12])
      translate([x, 0])
      item_tile_slot_2d();
    }
  }
}

// Weight-saving (?) cutouts.
module piece2() {
  difference() {
    piece1();
    
    translate([0, 0, -1])
    linear_extrude(height+2)
    offset(5)
    offset(-10)
    projection(cut=true)
    translate([0, 0, 1-height])
    piece1();
  }
}

piece1();