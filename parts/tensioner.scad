// Belt tensioner v2 — track, slider, shelf (see config.scad "belt tensioner v2").
// Rebuilt from Todor's final Tinkercad STLs (reference/level2/tensioner-*.stl).
//
// Part frame: x sideways (0 = tower centre), y = depth from the 2020 face toward
// the bed (the 2020 itself is at y < 0), z up from each part's bottom.
//
//   tensioner_track();  tensioner_slider();  tensioner_shelf();
//   tensioner_assembly();      -> the three in place (shelf bottom at z 0)
//   part = "track" | "slider" | "shelf" | "assembly"  (for -D exports)

include <../config.scad>

part = "assembly";
e = 0.01;

ext_hw  = extrusion / 2 + tens_fit_ext;         // 10.05: inner half-width of the arms
arm_ow  = tensioner_w / 2;                      // 14
depth   = tensioner_depth;                      // 31.5

// footprint shared by slider and shelf plate: 28 wide from the arms (8 back along the
// 2020) to the front, two 45° front corners; the 2020 notch at the back
module body_outline() {
    c = tens_front_ch;
    polygon([[-arm_ow, -tens_arm_back], [-ext_hw, -tens_arm_back], [-ext_hw, 0],
             [ ext_hw, 0], [ ext_hw, -tens_arm_back], [ arm_ow, -tens_arm_back],
             [ arm_ow, depth - c], [ arm_ow - c, depth],
             [-arm_ow + c, depth], [-arm_ow, depth - c]]);
}

// ---------------------------------------------------------------- track
track_back  = tens_track_tongue_t;                       // 3.6: plate back
track_front = track_back + tens_track_plate_t;           // 7.5: front face

module tensioner_track() {
    difference() {
        linear_extrude(tens_track_h) {
            translate([-tens_box_w / 2, track_back]) square([tens_box_w, tens_track_plate_t]);
            translate([-tens_track_tongue_w / 2, 0]) square([tens_track_tongue_w, track_back]);
        }
        for (z = tens_track_bolt_z) {
            translate([0, -e, z]) rotate([-90, 0, 0]) cylinder(d = tens_hole_m4, h = track_front + 1, $fn = 32);
            // head slot, 4 deep from the front, open to the nearer end
            open = z < tens_track_h / 2 ? -1 : 1;
            translate([0, track_front - 4, z]) rotate([-90, 0, 0]) hull() {
                cylinder(d = tens_head_slot, h = 4 + e, $fn = 48);
                translate([-tens_head_slot / 2, -open * tens_track_h - tens_head_slot / 2, 0])
                    cube([tens_head_slot, tens_head_slot, 4 + e]);
            }
        }
    }
}

// ---------------------------------------------------------------- slider
wall1_in  = track_front + tens_fit_face;        // 7.5  front wall, track side
wall1_out = wall1_in + tens_wall_t;             // 12
wall2_in  = wall1_out + tens_wall_gap;          // 27
claw_x    = tens_track_tongue_w / 2 + tens_fit_claw_x;   // 6.6
claw_y    = track_back - tens_fit_claw_y;               // 3.4
pocket_hw = arm_ow - tens_side_t;                       // 9.5

module tensioner_slider() {
    difference() {
        linear_extrude(tens_slider_h) difference() {
            body_outline();
            // channel for the track, leaving the claws behind its plate
            difference() {
                translate([-ext_hw, 0]) square([2 * ext_hw, wall1_in]);
                for (s = [-1, 1]) translate([s > 0 ? claw_x : -ext_hw, 0]) square([ext_hw - claw_x, claw_y]);
            }
        }
        // idler pocket between the bearing walls, above the floor
        translate([-pocket_hw, wall1_out, tens_floor_t]) cube([2 * pocket_hw, tens_wall_gap, tens_slider_h]);
        // bearing pockets from the inside, stop lip on the outer side of each wall
        for (w = [[wall1_out, 90], [wall2_in, -90]]) translate([0, w[0], tens_shaft_z]) rotate([w[1], 0, 0]) {
            translate([0, 0, -e]) cylinder(d = tens_bearing_d, h = tens_bearing_depth + e, $fn = 64);
            cylinder(d = tens_bearing_lip_d, h = tens_wall_t + 1, $fn = 48);
        }
        // tension bolt: hex pocket for the head (open to the top), hole through the floor
        translate([0, tens_bolt_y, -e]) cylinder(d = tens_hole_m4_clear, h = tens_head_hole_t + 2 * e, $fn = 32);
        translate([0, tens_bolt_y, tens_head_hole_t])
            cylinder(d = tens_head_hex_af / cos(30), h = tens_slider_h, $fn = 6);
        // belt pin holes: push the belt around the idler from below, no disassembly
        for (s = [-1, 1]) translate([s * tens_floor_hole_x, tens_bolt_y, -e])
            cylinder(d = tens_floor_hole_d, h = tens_floor_t + 2 * e, $fn = 16);
    }
}

// ---------------------------------------------------------------- shelf
module tensioner_shelf() {
    zp = tens_shelf_h - tens_shelf_plate_t;      // 12: plate bottom
    bz = tens_shelf_bolt_z;
    difference() {
        intersection() {
            linear_extrude(tens_shelf_h) body_outline();
            // side profile: sloped block under the plate, plate to the front
            rotate([90, 0, 90]) translate([0, 0, -arm_ow - 1]) linear_extrude(2 * arm_ow + 2)
                polygon([[-tens_arm_back - 1, 0], [tens_shelf_front_low, 0], [tens_shelf_front_high, zp],
                         [depth + 1, zp], [depth + 1, tens_shelf_h], [-tens_arm_back - 1, tens_shelf_h]]);
        }
        // M4 into the 2020 slot + head slot (arch, open at the bottom)
        translate([0, -e, bz]) rotate([-90, 0, 0]) cylinder(d = tens_hole_m4, h = 4 + 2 * e, $fn = 32);
        translate([0, 4, bz]) rotate([-90, 0, 0]) hull() {
            cylinder(d = tens_head_slot, h = depth, $fn = 48);
            translate([-tens_head_slot / 2, 0, 0]) cube([tens_head_slot, bz + 1, depth]);
        }
        // tension bolt
        translate([0, tens_bolt_y, zp - 1]) cylinder(d = tens_hole_m4_clear, h = tens_shelf_plate_t + 2, $fn = 32);
        // belt pin holes, in line with the slider's
        for (s = [-1, 1]) translate([s * tens_floor_hole_x, tens_bolt_y, zp - 1])
            cylinder(d = tens_floor_hole_d, h = tens_shelf_plate_t + 2, $fn = 16);
    }
}

module tensioner_assembly() {
    z1 = tens_shelf_h + tens_track_tens_gap;
    color("lightsteelblue") tensioner_shelf();
    color("tan")    translate([0, 0, z1]) tensioner_track();
    color("orange") translate([0, 0, z1]) tensioner_slider();
}

if (part == "track")    tensioner_track();
if (part == "slider")   tensioner_slider();
if (part == "shelf")    tensioner_shelf();
if (part == "assembly") tensioner_assembly();
