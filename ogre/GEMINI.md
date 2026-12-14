# Workspace Rules

## STL Export Format
- Always export STL files in **binary STL** format — never ASCII STL.
- When exporting with OpenSCAD (`openscad`), always pass `--export-format binstl` (e.g., `openscad --export-format binstl -o stl/<name>.stl cad/<name>.scad`).
- When exporting with Python / `trimesh`, use binary STL (`mesh.export(path, file_type="stl")`, never `stl_ascii`).
- When validating exported STLs, verify binary format (`file_size == 84 + 50 * triangle_count`) alongside watertightness, single-shell (`shells == 1`), and `z = 0` bed contact.
