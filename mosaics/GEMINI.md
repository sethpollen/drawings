# 3D-Printed Stained-Glass Bas-Relief Mosaic Process

This workspace holds multi-color 3D-printed bas-relief mosaics designed for
single-extruder FDM printing (0.4 mm nozzle, PLA, no MMU required). Each mosaic
consists of a 3D printed backing frame into which separately printed,
color-grouped colored tiles are glued. The frame has cavities to accept the
colored tiles, holding each one in place as it is glued. The frame may inclue
raised fences (typically black) which show through between the colored tiles.
The colored tiles will often have interesting textures on their exposed surface.

## File layout

For each new piece, create a project directory under this workspace's root
directory (which contains this GEMINI.md file). Create appropriate .gitignore
files to avoid putting intermediate results (like preview PNGs or __pycache__
files) into GitHub.

## Creative process

Usually the piece will start with a 2D color image that I want you to adapt into
a mosaic. You will study the image and adapt it to a "mosaic" style with a
smaller number of colors, while retaining the essential characteristics of the
image. We'll work together to brainstorm interesting textures to use for each
colored tile.

Usually, I will want the mosaic to match the contours of the source image
precisely. As part of the creative process, you should overlay the mosaic
preview on top of the original image, to see how well they match. If the objects
in the mosaic do not cleanly overlie the objects in the original, you need to
keep working on it. I would rather have a detailed, precise match of the shapes,
even if it means you have to write more code to capture all of the details.

## Tools

To generate the 3D models, you can use software installed on this machine,
including OpenSCAD, Blender, and Python tools like SciPy or Trimesh.

## Visual style

It is acceptable to etch grooves into the colored tiles to capture subtle
contours from the original image. This is a useful technique for areas where it
would not be appropriate to have a thick black line showing through, as between
two discrete tiles.

## 3D printer settings

When fitting pieces together, always use an XY clearance of 0.2mm on all sides.
When printing large pieces (like the backing frame), add square "adhesion tags"
to straight edges near the corners. These tags should be 0.4mm thick (2 layers)
and about 8mm wide. These take the place of brims; I find them easier to remove
by just snipping them off with flush cutters.
