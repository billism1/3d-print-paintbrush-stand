# Paintbrush Drying Holder

A 3D-printable stand designed for drying paintbrushes in an elementary school art class. Paintbrushes stand upside-down in holes so bristles can air-dry without resting on a surface. The stand consists of a top tray and a bottom tray separated by a configurable gap.

## Features

- **Parametric design** — adjust tray size, hole diameter, spacing, edge margins, and overall stand height; the hole grid is calculated automatically.
- **Two-tray stand** — top and bottom trays with individually togglable build flags.
- **FDM-friendly** — prints flat with no supports required.
- **Rounded corners** — comfortable to handle with configurable edge radius.

## Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `tray_width` | 240 mm | Overall tray width (X axis) |
| `tray_length` | 190 mm | Overall tray length (Y axis) |
| `tray_thickness` | 12 mm | Tray plate thickness |
| `tray_paintbrush_hole_diameter` | 35 mm | Diameter of each paintbrush hole |
| `tray_paintbrush_hole_edge_margin` | 10 mm | Minimum distance from hole edge to tray edge |
| `tray_paintbrush_hole_spacing` | 45 mm | Centre-to-centre distance between holes |
| `tray_edge_radius` | 10 mm | Fillet radius on the tray corners |
| `stand_height` | 150 mm | Total height of the stand (both trays + gap) |
| `build_top_tray` | true | Whether to render the top tray |
| `build_bottom_tray` | true | Whether to render the bottom tray |

## Usage

1. Open `paintbruch-holder.scad` in [OpenSCAD](https://openscad.org/).
2. Adjust parameters at the top of the file to suit your brushes and print bed.
3. Render (**F6**) and export to STL (**F7**).
4. Slice and print — no supports needed when printed flat side down.

## License

This project is provided as-is for personal and educational use.
