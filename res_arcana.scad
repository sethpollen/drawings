width = 241.2;
height = 58;

slot_slack = 1.3;

power_tile = [80, 112] + [slot_slack, slot_slack];
item_tile = [48, 68] + [slot_slack, slot_slack];
scroll_tile = [27, 42] + [slot_slack, slot_slack];
scroll_tile_stack = 18.5;
card = [67, 93] + [slot_slack, slot_slack];
first_player_d = 62.8;

wall = 4.5;

module pentagon_2d() {
  scale(184 * [1, 1])
  translate([0.44721, 0])
  circle(r=0.55279, $fn=5);
}

module exterior_2d() {
  roundoff = 5;
  
  hull()
  for (x = [roundoff, width-roundoff], y = [roundoff, width-roundoff])
  translate([x, y])
  circle(r=roundoff, $fn=12);
}

// A rectangular cavity, with a thumb hole.
module slot(dims, rim=12, thumb_hole_d=38) {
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

module piece() {
  power_tile_wall = [17, 32];

  difference() {
    linear_extrude(height)
    exterior_2d();
    
    // Chamfer bottom.
    chamfer = 4;
    for (r = [0, 90], x = [0, width], y = [0, width])
    translate([x, y])
    rotate([0, 90, r])
    linear_extrude(300)
    rotate([0, 0, 45])
    square(chamfer, center=true);
    
    // Pentagon.
    translate([0, 0, height-35.6])
    linear_extrude(height)
    translate([wall, 96.8+wall])
    pentagon_2d();

    // Card slot.
    translate([width-wall-card.x, width-wall-card.y, 1.8])
    slot(card);
    
    // Power tile slots.
    translate([0, 0, 2.8]) {
      translate([power_tile_wall.x, width-power_tile_wall.y, 0])
      rotate([0, 0, -90])
      slot(power_tile);

      translate([power_tile_wall.x+power_tile.y, power_tile_wall.y, 0])
      rotate([0, 0, 90])
      slot(power_tile);
    }

    // Item tile slot.
    translate([width-item_tile.x-wall-13, wall, height-29]) {
      slot(item_tile, rim=9, thumb_hole_d=27);
      
      // First player disk.
      translate([first_player_d/2-1.3, item_tile.y/2])
      linear_extrude(height)
      circle(d=first_player_d, $fn=40);
    }
        
    // Scroll tile slot.
    translate([width-scroll_tile_stack-wall-13, wall+item_tile.y+(width-2*wall-card.y-item_tile.y-scroll_tile.y)/2, height-scroll_tile.x-2]) {
      linear_extrude(height)
      scroll_tile_slot_2d();
      
      translate([0, 0, scroll_tile.x*0.62])
      linear_extrude(height)
      for (x = [-12, 12])
      translate([x, 0])
      scroll_tile_slot_2d();
    }
  }
}

piece();