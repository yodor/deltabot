// Belt tensioner v2 — track, slider, shelf (see config.scad "belt tensioner v2").
// Rebuilt from Todor's Tinkercad STLs (reference/level2/tensioner-*.stl).
//
// Part frame: x sideways (0 = tower centre), y = depth from the 2020 face toward
// the bed (the 2020 itself is at y < 0), z up from each part's bottom.
//
//   tensioner_track();  tensioner_slider();  tensioner_shelf();
//   tensioner_assembly();      -> the three in place (shelf bottom at z 0)
//   part = "track" | "slider" | "shelf" | "assembly"  (for -D exports)

include <../config.scad>

part = "slider";
e = 0.01;

ext_hw  = extrusion / 2 + tens_fit_ext;         // 10.05: inner half-width of the arms
box_hw  = tens_box_w / 2;                       // 10
arm_ow  = tensioner_w / 2;                      // 14
ch_y    = tens_arm_front + (arm_ow - box_hw) * 9 / 8;    // 12: chamfer end (4.5 deep for 4 wide)

// outline shared by slider and shelf: arms around the 2020, chamfer, body to `front`
module clamp_outline(front) {
    polygon([[-arm_ow, -tens_arm_back], [-ext_hw, -tens_arm_back], [-ext_hw, 0],
             [ ext_hw, 0], [ ext_hw, -tens_arm_back], [ arm_ow, -tens_arm_back],
             [ arm_ow, tens_arm_front], [ box_hw, ch_y], [ box_hw, front],
             [-box_hw, front], [-box_hw, ch_y], [-arm_ow, tens_arm_front]]);
}

// ---------------------------------------------------------------- track
track_front = tens_arm_front;                   // 7.5: front face of the track
track_back  = track_front - tens_track_plate_t; // 3.6: plate back = tongue front

module track_section() {
    translate([-box_hw, track_back]) square([tens_box_w, tens_track_plate_t]);
    translate([-tens_track_tongue_w / 2, 0]) square([tens_track_tongue_w, track_back]);
}

module tensioner_track() {
    difference() {
        linear_extrude(tens_track_h) track_section();
        for (z = tens_track_bolt_z) {
            // bolt hole through
            translate([0, -e, z]) rotate([-90, 0, 0]) cylinder(d = tens_hole_m4, h = track_front + 1, $fn = 32);
            // head slot, 4 deep from the front, open to the nearer end
            open = z < tens_track_h / 2 ? -1 : 1;
            translate([0, track_front - 4, z]) rotate([-90, 0, 0]) hull() {
                cylinder(d = tens_head_slot, h = 4 + e, $fn = 48);
                translate([0, -open * tens_track_h, 0])
                    translate([-tens_head_slot / 2, -tens_head_slot / 2, 0])
                        cube([tens_head_slot, tens_head_slot, 4 + e]);
            }
        }
    }
}

// ---------------------------------------------------------------- slider
wall1_in  = track_front + tens_fit_face;        // 7.5  front wall, track side
wall1_out = wall1_in + tens_wall_t;             // 12
wall2_in  = wall1_out + tens_wall_gap;          // 27
wall2_out = wall2_in + tens_wall_t;             // 31.5  = tensioner_depth
claw_x    = tens_track_tongue_w / 2 + tens_fit_claw_x;   // 6.6
claw_y    = track_back - tens_fit_claw_y;               // 3.4
side_in   = box_hw - tens_side_t;                       // 7.5

module tensioner_slider() {
    difference() {
        union() {
            // arms + front wall + chamfer, full height
            linear_extrude(tens_slider_h) difference() {
                clamp_outline(wall1_out);
                translate([-ext_hw, 0]) square([2 * ext_hw, wall1_in]);   // track channel
            }
            // claws behind the track plate
            for (s = [-1, 1]) linear_extrude(tens_slider_h)
                translate([s > 0 ? claw_x : -ext_hw, 0]) square([ext_hw - claw_x, claw_y]);
            // outer bearing wall
            translate([-box_hw, wall2_in, 0]) cube([tens_box_w, tens_wall_t, tens_slider_h]);
            // floor with 45° fillets to both walls (centre part)
            rotate([90, 0, 90]) translate([0, 0, -box_hw]) linear_extrude(tens_box_w)
                polygon([[wall1_out - e, 0], [wall2_in + e, 0],
                         [wall2_in + e, tens_floor_t + tens_floor_ch], [wall2_in, tens_floor_t + tens_floor_ch],
                         [wall2_in - tens_floor_ch, tens_floor_t], [wall1_out + tens_floor_ch, tens_floor_t],
                         [wall1_out, tens_floor_t + tens_floor_ch], [wall1_out - e, tens_floor_t + tens_floor_ch]]);
            // side gussets: low at the front, 45° up to the outer wall
            gus_top = tens_floor_t + (wall2_in - wall1_out - tens_floor_ch);   // 18
            for (s = [-1, 1]) translate([s > 0 ? side_in : -box_hw, 0, 0])
                rotate([90, 0, 90]) linear_extrude(tens_side_t)
                    polygon([[wall1_out - e, 0], [wall2_in + e, 0], [wall2_in + e, gus_top],
                             [wall2_in, gus_top], [wall1_out + tens_floor_ch, tens_floor_t],
                             [wall1_out, tens_floor_t + tens_floor_ch], [wall1_out - e, tens_floor_t + tens_floor_ch]]);
        }
        // tension bolt: hex pocket for the head (open to the top), hole through the floor
        translate([0, tens_bolt_y, -e]) cylinder(d = tens_hole_m4_clear, h = tens_head_hole_t + 2 * e, $fn = 32);
        translate([0, tens_bolt_y, tens_head_hole_t])
            cylinder(d = tens_head_hex_af / cos(30), h = tens_slider_h, $fn = 6);
        // bearing pockets from the inside, lip on the outer side of each wall
        for (w = [[wall1_out, -1], [wall2_in, 1]]) translate([0, w[0], tens_shaft_z]) {
            rotate([w[1] > 0 ? -90 : 90, 0, 0]) translate([0, 0, -e])
                cylinder(d = tens_bearing_d, h = tens_bearing_depth + e, $fn = 64);
            rotate([w[1] > 0 ? -90 : 90, 0, 0])
                cylinder(d = tens_bearing_lip_d, h = tens_wall_t + 1, $fn = 64);
        }
    }
}

// ---------------------------------------------------------------- shelf
module tensioner_shelf() {
    zp = tens_shelf_h - tens_shelf_plate_t;      // 12: plate bottom
    bz = tens_shelf_bolt_z;
    difference() {
        intersection() {
            linear_extrude(tens_shelf_h) clamp_outline(tensioner_depth);
            // body profile seen from the side: sloped block, plate on top, arms full height
            rotate([90, 0, 90]) translate([0, 0, -arm_ow - 1]) linear_extrude(2 * arm_ow + 2)
                polygon([[-tens_arm_back - 1, 0], [tens_shelf_front_low, 0], [tens_shelf_front_high, zp],
                         [tensioner_depth, zp], [tensioner_depth, tens_shelf_h], [-tens_arm_back - 1, tens_shelf_h]]);
        }
        translate([-ext_hw, -tens_arm_back - 1, -1]) cube([2 * ext_hw, tens_arm_back + 1, tens_shelf_h + 2]);  // 2020
        // M4 into the 2020 slot + head slot (arch, open at the bottom)
        translate([0, -e, bz]) rotate([-90, 0, 0]) cylinder(d = tens_hole_m4, h = 4 + 2 * e, $fn = 32);
        translate([0, 4, bz]) rotate([-90, 0, 0]) hull() {
            cylinder(d = tens_head_slot, h = tensioner_depth, $fn = 48);
            translate([-tens_head_slot / 2, 0, 0]) cube([tens_head_slot, bz + 1, tensioner_depth]);
        }
        // tension bolt
        translate([0, tens_bolt_y, zp - 1]) cylinder(d = tens_hole_m4_clear, h = tens_shelf_plate_t + 2, $fn = 32);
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
