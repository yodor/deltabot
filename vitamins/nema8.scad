// NEMA8 stepper (StepperOnline 8HS15-0604S). Origin: shaft axis, Z0 = mounting face, body up (+Z), shaft down.
include <../config.scad>

module nema8(len = nema8_len, shaft = nema8_shaft_len) {
    color("#333") difference() {
        translate([-nema8_size / 2, -nema8_size / 2, 0]) cube([nema8_size, nema8_size, len]);
        for (x = [-1, 1], y = [-1, 1])
            translate([x * nema8_hole_spacing / 2, y * nema8_hole_spacing / 2, -1]) cylinder(d = 2, h = 3.5);
    }
    color("silver") translate([0, 0, -nema8_boss_h]) cylinder(d = nema8_boss_d, h = nema8_boss_h);
    color("silver") translate([0, 0, -shaft]) cylinder(d = nema8_shaft_d, h = shaft);
}

nema8();
