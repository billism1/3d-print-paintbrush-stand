# Paintbrush Drying Holder

A 3D-printable stand designed for drying paintbrushes in an elementary school art class. Paintbrushes stand upside-down in holes so bristles can air-dry without resting on a surface. The stand consists of a top tray and a bottom tray separated by a configurable gap.

## Features

- **Parametric design** — adjust tray size, hole diameter, spacing, edge margins, and overall stand height; the hole grid is calculated automatically.
- **Two-tray stand** — top and bottom trays connected by printed rods, with individually togglable build flags.
- **Smart rod placement** — four corner rods plus automatically computed centre rods (single centre, diagonal pair, or axis-flanking pair) that avoid paintbrush holes.
- **FDM-friendly** — trays print flat with no supports; rods print on their side with a flat edge for bed adhesion.
- **Rounded corners** — comfortable to handle with configurable edge radius.

## Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `tray_width` | 240 mm | Overall tray width (X axis) |
| `tray_length` | 240 mm | Overall tray length (Y axis) |
| `tray_thickness` | 10 mm | Tray plate thickness |
| `tray_paintbrush_hole_diameter` | 35 mm | Diameter of each paintbrush hole |
| `tray_paintbrush_hole_edge_margin` | 10 mm | Minimum distance from hole edge to tray edge |
| `tray_paintbrush_hole_spacing` | 45 mm | Centre-to-centre distance between holes |
| `tray_edge_radius` | 10 mm | Fillet radius on the tray corners |
| `stand_height` | 140 mm | Total height of the stand (both trays + gap) |
| `rod_diameter` | 10 mm | Diameter of each connecting rod |
| `rod_socket_depth` | 8 mm | How deep each rod inserts into a tray |
| `rod_socket_clearance` | 0.3 mm | Extra clearance on socket diameter for snug fit |
| `rod_corner_inset` | 15 mm | Distance from tray corner to rod centre |
| `rod_flat_width` | 0.6 mm | Flat slice off rod for build-plate adhesion |
| `rod_hole_clearance` | 5 mm | Minimum gap between rod socket edge and paintbrush hole edge |
| `build_top_tray` | true | Whether to render the top tray |
| `build_bottom_tray` | true | Whether to render the bottom tray |
| `build_connecting_rods` | true | Whether to render the connecting rods |

## Assembly

The stand is assembled by inserting the printed rods into the socket holes on each tray. The bottom tray has sockets on its top face; the top tray has sockets on its bottom face.

## Usage

1. Open `paintbruch-holder.scad` in [OpenSCAD](https://openscad.org/).
2. Adjust parameters at the top of the file to suit your brushes and print bed.
3. Use the build flags to export each part separately (trays flat, rods on their flat side).
4. Render (**F6**) and export to STL (**F7**).
5. Slice and print — no supports needed.

## License

This project is provided as-is for personal and educational use.
