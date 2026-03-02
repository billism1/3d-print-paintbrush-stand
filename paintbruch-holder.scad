// =============================================================================
// Paintbrush Drying Holder – Elementary School Art Class
// =============================================================================
// A parametric tray with holes for standing paintbrushes upside-down to dry.
// Designed for FDM 3D printing (print flat side down, no supports needed).
// =============================================================================

// ---------------------------------------------------------------------------
// 1. Constants & Parameters
// ---------------------------------------------------------------------------

tray_width                       = 240;   // mm – overall tray width  (X axis)
tray_length                      = 240;   // mm – overall tray length (Y axis)
tray_thickness                   = 10;    // mm – tray plate thickness (Z axis)

tray_paintbrush_hole_diameter    = 35;    // mm – diameter of each paintbrush hole
tray_paintbrush_hole_edge_margin = 10;    // mm – minimum distance from hole edge to tray edge
tray_paintbrush_hole_spacing     = 45;    // mm – centre-to-centre spacing between holes

tray_edge_radius                 = 10;    // mm – fillet radius on vertical edges of plate

stand_height                     = 140;   // mm – total height of stand (both trays + gap between them)

rod_diameter                     = 10;    // mm – diameter of each connecting rod
rod_socket_depth                 = 8;    // mm – how deep the rod inserts into each tray
rod_socket_clearance             = 0.3;   // mm – extra clearance on socket diameter for snug fit
rod_corner_inset                 = 15;    // mm – distance from tray corner to rod centre
rod_flat_width                   = 0.6;   // mm – flat slice off one side for build-plate adhesion
rod_hole_clearance               = 5;     // mm – minimum gap between rod socket edge and paintbrush hole edge

// Build flags
build_top_tray                   = true;  // Whether to render the top tray
build_bottom_tray                = true;  // Whether to render the bottom tray
build_connecting_rods            = true;  // Whether to render the connecting rods
build_one_lonely_rod             = false; // Render a single rod off to the side (for printing multiple copies)

// Resolution
$fn = 180;

// ---------------------------------------------------------------------------
// 2. Derived Dimensions
// ---------------------------------------------------------------------------

// Minimum offset from tray edge to the centre of the nearest hole
_hole_inset = tray_paintbrush_hole_edge_margin + tray_paintbrush_hole_diameter / 2;

// Usable span for hole centres along each axis
_span_x = tray_width  - 2 * _hole_inset;
_span_y = tray_length - 2 * _hole_inset;

// Number of holes that fit along each axis
_cols = (_span_x >= 0) ? floor(_span_x / tray_paintbrush_hole_spacing) + 1 : 0;
_rows = (_span_y >= 0) ? floor(_span_y / tray_paintbrush_hole_spacing) + 1 : 0;

// Actual span occupied by the grid of hole centres
_grid_width  = (_cols > 1) ? (_cols - 1) * tray_paintbrush_hole_spacing : 0;
_grid_length = (_rows > 1) ? (_rows - 1) * tray_paintbrush_hole_spacing : 0;

// Origin of the grid, centred in the tray
_grid_origin_x = (tray_width  - _grid_width)  / 2;
_grid_origin_y = (tray_length - _grid_length) / 2;

// Gap between the two trays (stand_height minus both tray thicknesses)
_tray_gap = stand_height - 2 * tray_thickness;

// Connecting rod dimensions
_rod_length = _tray_gap + 2 * rod_socket_depth;   // Full rod length (gap + both insertions)
_rod_socket_d = rod_diameter + rod_socket_clearance; // Socket bore diameter

// Corner rod centre positions [x, y] – inset from each corner of the tray
_corner_rod_positions = [
    [rod_corner_inset,                  rod_corner_inset],
    [tray_width - rod_corner_inset,     rod_corner_inset],
    [tray_width - rod_corner_inset,     tray_length - rod_corner_inset],
    [rod_corner_inset,                  tray_length - rod_corner_inset]
];

// Minimum centre-to-centre distance between a rod socket and a paintbrush hole
_min_rod_hole_dist = _rod_socket_d / 2 + tray_paintbrush_hole_diameter / 2 + rod_hole_clearance;

// --- Centre rod computation ---
// Helper: minimum distance from a point to any paintbrush hole centre
function _min_dist_to_holes(px, py) =
    (_cols > 0 && _rows > 0)
    ? min([for (col = [0 : _cols - 1], row = [0 : _rows - 1])
           let(cx = _grid_origin_x + col * tray_paintbrush_hole_spacing,
               cy = _grid_origin_y + row * tray_paintbrush_hole_spacing)
           norm([cx - px, cy - py])])
    : _min_rod_hole_dist * 2;   // no holes → always clears

_center_x = tray_width  / 2;
_center_y = tray_length / 2;

// Option A: single rod at dead centre (only possible when cols or rows is even)
_center_rod_ok = _min_dist_to_holes(_center_x, _center_y) >= _min_rod_hole_dist;

// Option B: two rods on a diagonal through the centre
//           (best when both cols and rows are odd, so the dead centre has a hole)
_odd_both = (_cols % 2 == 1) && (_rows % 2 == 1);
_diag_offset = tray_paintbrush_hole_spacing / 2;
_diag1 = [_center_x - _diag_offset, _center_y - _diag_offset];
_diag2 = [_center_x + _diag_offset, _center_y + _diag_offset];
_diag_ok = (_min_dist_to_holes(_diag1[0], _diag1[1]) >= _min_rod_hole_dist)
        && (_min_dist_to_holes(_diag2[0], _diag2[1]) >= _min_rod_hole_dist);

// Option C: two rods flanking the centre along X (width-wise)
_flank_offset = tray_paintbrush_hole_spacing / 2;
_flank_x1 = [_center_x - _flank_offset, _center_y];
_flank_x2 = [_center_x + _flank_offset, _center_y];
_flank_x_ok = (_min_dist_to_holes(_flank_x1[0], _flank_x1[1]) >= _min_rod_hole_dist)
           && (_min_dist_to_holes(_flank_x2[0], _flank_x2[1]) >= _min_rod_hole_dist);

// Option D: two rods flanking the centre along Y (length-wise)
_flank_y1 = [_center_x, _center_y - _flank_offset];
_flank_y2 = [_center_x, _center_y + _flank_offset];
_flank_y_ok = (_min_dist_to_holes(_flank_y1[0], _flank_y1[1]) >= _min_rod_hole_dist)
           && (_min_dist_to_holes(_flank_y2[0], _flank_y2[1]) >= _min_rod_hole_dist);

// Priority: if odd×odd → diagonal first; otherwise → single centre first;
//           then flank-X → flank-Y → none
_center_rod_positions = (_odd_both && _diag_ok)
    ? [_diag1, _diag2]
    : (_center_rod_ok
        ? [[_center_x, _center_y]]
        : (!_odd_both && _diag_ok
            ? [_diag1, _diag2]
            : (_flank_x_ok
                ? [_flank_x1, _flank_x2]
                : (_flank_y_ok
                    ? [_flank_y1, _flank_y2]
                    : []))));

_center_rod_label = (_odd_both && _diag_ok) ? "2 rods diagonal centre"
    : (_center_rod_ok ? "1 centre rod"
    : (!_odd_both && _diag_ok ? "2 rods diagonal centre"
    : (_flank_x_ok ? "2 rods flanking centre (width-wise)"
    : (_flank_y_ok ? "2 rods flanking centre (length-wise)"
    : "no centre rods (insufficient clearance)"))));

// Combined rod positions (corners + centre)
_rod_positions = concat(_corner_rod_positions, _center_rod_positions);

// Echo the computed layout for quick reference
echo(str("Paintbrush holes: ", _cols, " × ", _rows,
         " = ", _cols * _rows, " holes"));
echo(str("Tray gap: ", _tray_gap, " mm"));
echo(str("Rod length: ", _rod_length, " mm"));
echo(str("Centre rods: ", _center_rod_label));
echo(str("Total rods: ", len(_rod_positions)));

// ---------------------------------------------------------------------------
// 3. Helper / Utility Modules
// ---------------------------------------------------------------------------

/// Rounded rectangle centred at the XY origin.
/// @param size  [width, length, height]
/// @param r     corner fillet radius (XY plane)
module rounded_rect(size, r) {
    // Clamp radius so it never exceeds half the smallest XY dimension
    _r = min(r, size.x / 2, size.y / 2);
    translate([_r, _r, 0])
        hull() {
            for (x = [0, size.x - 2 * _r], y = [0, size.y - 2 * _r])
                translate([x, y, 0])
                    cylinder(r = _r, h = size.z);
        }
}

// ---------------------------------------------------------------------------
// 4. Component Modules
// ---------------------------------------------------------------------------

/// A tray plate: rounded-corner rectangle with paintbrush holes and rod sockets.
/// @param socket_from_top  if true, rod sockets open from the top face; if false, from the bottom.
module tray(socket_from_top = false) {
    difference() {
        // --- Solid tray plate ---
        rounded_rect([tray_width, tray_length, tray_thickness], tray_edge_radius);

        // --- Paintbrush holes (skip any that are too close to a rod socket) ---
        for (col = [0 : _cols - 1], row = [0 : _rows - 1]) {
            cx = _grid_origin_x + col * tray_paintbrush_hole_spacing;
            cy = _grid_origin_y + row * tray_paintbrush_hole_spacing;

            // Closest distance from this hole centre to any rod centre
            _closest = min([for (pos = _rod_positions)
                            norm([cx - pos[0], cy - pos[1]])]);

            if (_closest >= _min_rod_hole_dist)
                translate([cx, cy, -0.01])
                    cylinder(d  = tray_paintbrush_hole_diameter,
                             h  = tray_thickness + 0.02);
        }

        // --- Rod sockets (blind holes) ---
        _socket_z = socket_from_top
                    ? tray_thickness - rod_socket_depth
                    : -0.01;
        _socket_h = rod_socket_depth + 0.01;
        for (pos = _rod_positions)
            translate([pos[0], pos[1], _socket_z])
                cylinder(d = _rod_socket_d, h = _socket_h);
    }
}

/// The top drying tray (rod sockets open from the bottom).
module top_tray() {
    tray(socket_from_top = false);
}

/// The bottom tray (rod sockets open from the top).
module bottom_tray() {
    tray(socket_from_top = true);
}

/// A single connecting rod, printed on its side with a flat edge for bed adhesion.
/// The rod is oriented along Z (standing up) for assembly reference;
/// when printed it should be laid on the flat side.
module connecting_rod() {
    difference() {
        // Full cylinder rod
        cylinder(d = rod_diameter, h = _rod_length);

        // Slice a flat along the full length for build-plate adhesion when
        // printed on its side.  The flat is cut from one edge of the rod.
        translate([rod_diameter / 2 - rod_flat_width, -rod_diameter, -0.01])
            cube([rod_diameter, rod_diameter * 2, _rod_length + 0.02]);
    }
}

// ---------------------------------------------------------------------------
// 5. Assembly (top-level geometry)
// ---------------------------------------------------------------------------

if (build_bottom_tray) bottom_tray();
if (build_top_tray)    translate([0, 0, stand_height - tray_thickness]) top_tray();

// Connecting rods – positioned between the trays in the assembly view.
// For actual printing, export each rod individually (lying on the flat side).
if (build_connecting_rods) {
    for (pos = _rod_positions)
        translate([pos[0], pos[1], tray_thickness - rod_socket_depth])
            connecting_rod();
}

// Single rod for printing – placed off to the side, lying on its flat.
if (build_one_lonely_rod) {
    translate([tray_width + 20, 0, 0])
        rotate([0, -90, 0])
            connecting_rod();
}
