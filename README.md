# Sakura Ice Roadster · 樱雪
Version 1.0 · Christoph

An independent animated 3D artwork featuring pearl-silver bodywork, ice-blue crystal lines, silver-haired anime artwork, and drifting cherry petals.

## Files
- `Sakura-Ice-Refined.glb`: finalized glTF 2.0 model with embedded materials and seven animation clips.
- `project.godot`: standalone Godot 3 project, opening `Showroom.tscn`.
- `preview.html`: interactive browser gallery (local HTTP; Model Viewer library loaded from its CDN).
- `preview/`: twelve 960 × 600 JPEG images of the artwork and its animated components.
- `manifest.json`: SHA-256 and file sizes.
- `verify.py`: local package integrity verification.

## Open
Import `project.godot` in Godot 3.x and run the Showroom scene. Drag the mouse to orbit; the buttons play the animation clips. The browser preview provides additional lighting and camera controls. Serve this folder using `python3 -m http.server 8766` and open `http://127.0.0.1:8766/preview.html`.

## Credits
Original vehicle model: vecarz / heynic, [Tesla Roadster 2020 | www.vecarz.com](https://sketchfab.com/3d-models/tesla-roadster-2020-wwwvecarzcom-fac3d813620f4c4a95da1933c2592069), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Modified geometry, texture UVs, livery artwork, materials, optical meshes, movable panels and demonstration animations.
