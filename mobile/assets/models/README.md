# The 3D models

## teeth.glb

The permanent teeth of the left side (the right side is mirrored in the app) and both gums.

- **Teeth:** anatomical models by the University of Dundee, School of Dentistry
  ([source files](https://github.com/sameralseedbth-Dental/dental-3d-models)), licence CC BY 4.0.
  Changed: closed, simplified, placed in the arch and coloured by height.
- **Gums:** made for this project. `b21`, `b26`, `b31` and `b36` are the blocks of gum round the teeth of the calculus and plaque
  scores; another tooth shows without one.

Vertex colour alpha is the height on the tooth: .5 at the gum margin, 1 at the biting edge, 0 at the
root tip. `assets/materials/tooth.fmat` depends on it.

## mouth.glb

The open mouth without its teeth, made for this project. Each node is one area, named `part-number`; `rest` and `raised` are the
two positions of the tongue. Vertex colour alpha is the number * 12 / 255, and `assets/materials/mouth.fmat` colours by it.

0 skin, 1 and 2 upper and lower lip, 3 and 4 inside of the lips, 5 vestibule, 6 and 7 upper and lower gum, 8 hard palate, 9 soft
palate, 10 and 11 cheeks, 12 to 14 top, edge and underside of the tongue, 15 floor, 16 throat.
`lib/shared/clinical/tooth3d/mouth_regions.dart` says which areas of form F1 they belong to.
