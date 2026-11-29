// Parametric fan duct for Delta Smart Effector
//
// Distributed under the terms of the Creative Commons
// Attribution-ShareAlike 3.0 Unported (CC BY-SA 3.0) license
// https://creativecommons.org/licenses/by-sa/3.0/

ringDegrees = 260; // Number of degrees of surround (180-360)

// Variables you might want/need to adjust to adapt this part....
torusRadius = 4; // radius of the circle that's extruded into the fan duct
fanVentRadius = 25; // radius of center of fan duct torus

fanShellThickness = 1.2; // thickness of this part's shell

targetZ = -4; // target of airflow (how far below duct streams converge)
fanHoleRadius = 0.9; // radius of each airflow exit hole

$fn=128; // Default number of segments in circles & cylinders

// Variables related to screws....

// Increase this if your slicer or printer make holes too tight.
extra_radius = 0.1;

// Major diameter of metric 3mm thread.
m3_major = 2.85;
m3_radius = m3_major/2 + extra_radius;
m3_head_radius = m3_radius * 2;


// Compute some more variables up front....

targetAngle = atan((fanVentRadius)/(targetZ-torusRadius));
targetHyp = sqrt((pow((fanVentRadius),2)+pow((targetZ-torusRadius),2)));

// ============================================================
//
// Main section; build everything....
//
// ============================================================


difference() {
    union() {
        // The fan vent torus or partial torus
        translate([0,0,torusRadius])
            partTorus(fanVentRadius, torusRadius, ringDegrees, 90);
        // The duct from the fan mount to the torus
    }

    
    // Hollow out the air vent torus
    translate([0,0,torusRadius])
        partTorus(fanVentRadius, torusRadius-fanShellThickness, ringDegrees, 32);
    
    // Create holes for air to exit the toroidal vent
    for (a =[99-(ringDegrees/2):20:90+(ringDegrees/2)]) {
        fanVentHole(a);
    } // for()
} // difference() -- whole structure


// ============================================================
//
// Modules related to the toroidal air vent
//
// ============================================================

// Create a full 360-degree torus.
// revRadius = radius of the whole torus
// cirRadius = radius of circle that's extruded into the torus
// fn = $fn
module torus(revRadius, cirRadius, fn) {
    $fn=fn;
    xLimit = revRadius + cirRadius;
    rotate_extrude(convexity = 10) translate([revRadius, 0, 0]) {
        hull() {
            translate([-cirRadius*1.5, -cirRadius*3/4]) circle(r=cirRadius/4);
            circle(r = cirRadius);
        }
    }
} // torus()

// Create an isosceles triangle with Z height of torusRadius*2,
// mathematical height (in our Y dimension) of yHeight, and a
// base (X) size determined by fullAngle, which must be between
// 0 and 180 (exclusive)
// Special case: If fullAngle is outside the specified range,
// instead create a cube of size [2*yHeight, yHeight, 2*torusRadius].
// The point is to use this triangle (or cube) to cut off the
// unwanted part of the fan duct's torus.
module triangle(yHeight, fullAngle) {
    if ((fullAngle > 0) && (fullAngle < 180)) {
        angle = fullAngle/2;
        hyp = yHeight/cos(angle);
        x = sqrt(pow(hyp,2) - pow(yHeight, 2));
        translate([0,-yHeight,-torusRadius])
        linear_extrude(height = torusRadius*2)
            polygon(points = [[0, yHeight], [-x, 0], [x, 0]]);
    } else {
        translate([-yHeight,-yHeight,-torusRadius])
            cube([yHeight*2, yHeight, torusRadius*2]);
    }
} // triangle()

// Create a tear-shaped piece to smooth out the end of the
// fan vent's partial torus.
module endPlug(cirRadius, angle) {
    rotate([0,0,angle]) 
    hull() {
        sphere(cirRadius);
        translate([-cirRadius*1.5, 0, -cirRadius*3/4])
            sphere(cirRadius/4);
    }
} // endPlug()

// Create a partial torus, spanning the specified angle.
// revRadius = radius of the whole torus
// cirRadius = radius of circle that's extruded into the torus
// angle = amount of the torus, in degrees (180-360)
// fn = $fn
module partTorus(revRadius, cirRadius, angle, fn) {
    if (angle < 360) {
        epAngle = (360-angle)/2;
        yHeight = revRadius+cirRadius;
        difference() {
            torus(revRadius, cirRadius, fn);
            triangle(yHeight, 360-angle);
        }
        translate([fanVentRadius*sin(epAngle), -fanVentRadius*cos(epAngle), 0])
            endPlug(cirRadius, 90-(angle/2));
        translate([-fanVentRadius*sin(epAngle), -fanVentRadius*cos(epAngle), 0])
            endPlug(cirRadius, 90+(angle/2));
    } else {
        torus(revRadius, cirRadius, fn);
    }
} // partTorus()

// Create a single hole for the airflow to exit
module fanVentHole(angle) {
    translate([0,0,targetZ]) 
    rotate([0,targetAngle,-angle]) 
        #cylinder(r=fanHoleRadius,h=targetHyp, $fn=16);
} // fanVentHole()


