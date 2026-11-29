// NEMA8 stepper. Origin: shaft axis, Z0 = mounting face, body up (+Z), shaft down.
include <../config.scad>

module nema8(len = nema8_len, shaft = 20) {
    color("#333") translate([-nema8_size / 2, -nema8_size / 2, 0]) cube([nema8_size, nema8_size, len]);
    color("silver") translate([0, 0, -1.5]) cylinder(d = nema8_boss_d, h = 1.5);
    color("silver") translate([0, 0, -shaft]) cylinder(d = nema8_shaft_d, h = shaft);
}

nema8();
