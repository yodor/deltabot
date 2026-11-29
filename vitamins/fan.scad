// Axial fan, square frame. Origin: centre; airflow along +Z.
module axial_fan(size = 20, t = 6) {
    color("#111") difference() {
        translate([-size / 2, -size / 2, -t / 2]) cube([size, size, t]);
        cylinder(d = size - 2, h = t + 1, center = true);
    }
    color("#444") cylinder(d = size * 0.4, h = t - 1, center = true);
}
axial_fan();
