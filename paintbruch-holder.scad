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
tray_length                      = 190;   // mm – overall tray length (Y axis)
tray_thickness                   = 12;    // mm – tray plate thickness (Z axis)

tray_paintbrush_hole_diameter    = 35;    // mm – diameter of each paintbrush hole
tray_paintbrush_hole_edge_margin = 10;    // mm – minimum distance from hole edge to tray edge
tray_paintbrush_hole_spacing     = 45;    // mm – centre-to-centre spacing between holes

tray_edge_radius                 = 10;    // mm – fillet radius on vertical edges of plate

stand_height                     = 150;   // mm – total height of stand (both trays + gap between them)

// Build flags
build_top_tray                   = true;  // Whether to render the top tray
build_bottom_tray                = true;  // Whether to render the bottom tray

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

// Echo the computed layout for quick reference
echo(str("Paintbrush holes: ", _cols, " × ", _rows,
         " = ", _cols * _rows, " holes"));
echo(str("Tray gap: ", _tray_gap, " mm"));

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

/// A tray plate: rounded-corner rectangle with a grid of paintbrush holes.
module tray() {
    difference() {
        // --- Solid tray plate ---
        rounded_rect([tray_width, tray_length, tray_thickness], tray_edge_radius);

        // --- Paintbrush holes ---
        for (col = [0 : _cols - 1], row = [0 : _rows - 1]) {
            cx = _grid_origin_x + col * tray_paintbrush_hole_spacing;
            cy = _grid_origin_y + row * tray_paintbrush_hole_spacing;

            translate([cx, cy, -0.01])
                cylinder(d  = tray_paintbrush_hole_diameter,
                         h  = tray_thickness + 0.02);
        }
    }
}

/// The top drying tray.
module top_tray() {
    tray();
}

/// The bottom tray (identical to the top tray for now).
module bottom_tray() {
    tray();
}

// ---------------------------------------------------------------------------
// 5. Assembly (top-level geometry)
// ---------------------------------------------------------------------------

if (build_bottom_tray) bottom_tray();
if (build_top_tray)    translate([0, 0, stand_height - tray_thickness]) top_tray();
