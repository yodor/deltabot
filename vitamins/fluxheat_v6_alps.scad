// Mellow FluxHeat V6 hotend with ALPS pressure sensor — envelope model.
// Origin: nozzle axis, Z0 = top face of the ALPS ring (bolts to hotend mount).
include <../config.scad>

module fluxheat_v6_alps() {
    // ALPS sensor ring
    color("silver") difference() {
        translate([0, 0, -alps_h]) cylinder(d = alps_d, h = alps_h);
        translate([0, 0, -alps_h - 1]) cylinder(d = 4.2, h = alps_h + 2);
        for (a = [45:90:315]) rotate(a) translate([hotend_stack_hole_r, 0, -alps_h - 1])
            cylinder(d = 3, h = alps_h + 2);
    }
    // heatsink (fins as an envelope)
    color("gainsboro") translate([0, 0, -alps_h - heatsink_h]) cylinder(d = heatsink_d, h = heatsink_h);
    // heat break / screws region
    color("dimgray") translate([0, 0, -alps_h - heatsink_h - heater_gap - 0.1]) cylinder(d = 6, h = heater_gap + 0.2);
    // heater core in silicone sock
    color("#222") translate([-sock_w / 2, -sock_d / 2, -alps_h - hotend_len + 2])
        cube([sock_w, sock_d, sock_h - 2]);
    // nozzle
    color("goldenrod") translate([0, 0, -alps_h - hotend_len]) cylinder(d1 = 1, d2 = 7, h = 3);
}

fluxheat_v6_alps();
