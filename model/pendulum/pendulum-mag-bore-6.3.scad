// The source mesh is in millimetres, with the shaft on the +Y axis.
shaft_tip_y = 14;
magnet_diameter = 6.30;
magnet_depth = 3.30;
push_out_diameter = 2.50;

difference() {
    import("../meshes/pendulum.stl", convexity = 10);
    translate([0, shaft_tip_y - magnet_depth, 0])
        rotate([-90, 0, 0])
            cylinder(h = magnet_depth + 1, d = magnet_diameter, $fn = 180);
    // Open the blind cap at the back of the existing axial passage.
    translate([0, -3.1, 0])
        rotate([-90, 0, 0])
            cylinder(h = 2, d = push_out_diameter, $fn = 288);
}
