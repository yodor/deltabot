// Tensioner v2 on a piece of 2020: assembled and exploded side by side.
include <../config.scad>
use <../parts/tensioner.scad>

module ext2020(h) color("gray", 0.45) translate([-10, -20, 0]) cube([20, 20, h]);
module bearing() color("silver") rotate([-90, 0, 0]) difference() { cylinder(d = 10, h = 4, $fn = 48); translate([0, 0, -1]) cylinder(d = 5, h = 6, $fn = 32); }
// 16T GT2 / 5 mm bore, 14.5 long: hub (track side) + toothed part between two Ø13 flanges
module idler() color("dimgray") rotate([-90, 0, 0]) {
    cylinder(d = 13, h = 7, $fn = 48);                               // hub with M2 grub
    translate([0, 0, 7])    cylinder(d = 13, h = 1, $fn = 48);       // flange
    translate([0, 0, 8])    cylinder(d = 9.7, h = 5.5, $fn = 48);    // teeth (6 mm belt)
    translate([0, 0, 13.5]) cylinder(d = 13, h = 1, $fn = 48);       // flange
}

z1 = tens_shelf_h + tens_track_tens_gap;
// assembled
translate([-40, 0, 0]) {
    ext2020(70);
    tensioner_assembly();
    translate([0, 0, z1 + tens_shaft_z]) {
        color("lightgray") translate([0, 7.5, 0]) rotate([-90, 0, 0]) cylinder(d = 5, h = 24, $fn = 24);   // 5 x 24 h6 pin
        translate([0, 12 - 4, 0]) bearing();
        translate([0, 27, 0]) bearing();
        translate([0, 12.25, 0]) idler();
    }
}
// exploded
translate([40, 0, 0]) {
    ext2020(110);
    color("lightsteelblue") tensioner_shelf();
    color("tan") translate([0, 0, 45]) tensioner_track();
    color("orange") translate([0, 25, 45]) tensioner_slider();
}
