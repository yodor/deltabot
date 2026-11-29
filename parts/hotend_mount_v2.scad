// Hotend mount v2 — platform for the FluxHeat V6 + ALPS ring, three legs.
// The ALPS ring bolts to the platform underside (z hotend_mount_under_z) with
// up to 4 M3 (r 8 @ 45°); the extruder sits on top and is bolted from below.
// Print upside down (platform on the bed). ASA.
include <../config.scad>

module hmv2_outline() {
    hull() {
        for (l = hmv2_legs) translate(l) circle(r = hmv2_pad_r);
        circle(r = hmv2_center_r);
        translate([xv2_x[0], xv2_base_y_min]) square([xv2_x[1] - xv2_x[0], xv2_y[1] - xv2_base_y_min]);
    }
}

module hotend_mount_v2() {
    z0 = effector_t;                      // stands on the effector top
    difference() {
        union() {
            translate([0, 0, hotend_mount_under_z]) linear_extrude(hmv2_platform_t) hmv2_outline();
            for (l = hmv2_legs) translate([l[0], l[1], z0]) {
                cylinder(d1 = hmv2_foot_d, d2 = hmv2_leg_d, h = hmv2_foot_h);
                cylinder(d = hmv2_leg_d, h = hotend_mount_under_z - z0 + 0.1);
            }
        }
        // clearance for the hanging extruder motor
        translate([xv2_motor_xy[0], xv2_motor_xy[1], 0])
            cube([nema8_size + 3, nema8_size + 3, 200], center = true);
        // leg screws: M3 from the top, long, into the effector
        for (l = hmv2_legs) translate([l[0], l[1], 0]) {
            cylinder(d = m3_clear, h = 100);
            translate([0, 0, hotend_mount_top_z - 3.5]) cylinder(d = m3_head_d, h = 10);
        }
        // ALPS ring: centre hole + 4 screws with head pockets on top
        cylinder(d = 4.2, h = 100);
        for (a = [45:90:315]) rotate(a) translate([hotend_stack_hole_r, 0, 0]) {
            cylinder(d = m3_clear, h = 100);
            translate([0, 0, hotend_mount_top_z - 3]) cylinder(d = m3_head_d, h = 10);
        }
        // extruder bolts: M3 from below into inserts in the extruder
        for (b = xv2_base_bolts) translate([b[0], b[1], 0]) {
            cylinder(d = m3_clear, h = 100);
            translate([0, 0, hotend_mount_under_z - 1]) cylinder(d = m3_head_d, h = 1 + 3);
        }
    }
}

hotend_mount_v2();
