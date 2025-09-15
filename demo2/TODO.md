# dev roadmap

## continue moveset code

change movement system, cross button makes you move by 1 step, keep it to move freely
remove movement without buttons

make attacks auto aima and track
the tarrget is lockon, otherwise closest enenmy, otherwise where pointing with right stick
during physics process align final pose with enemy torso

poses are chosen based on current pose

maybe make stages for attacks

## improve character mesh

edit in blender to make i 1.80 meter tall
fix baricenter to leg start adjust leg length
make ragdoll / skeleton
rotate head to camera direction IK
maybe move arms IK
maybe move legs IK

## refactor game speed

Base movement speed and acceleration based on zornhau,
180deg sword rotation (90h+90v), 1 meter sword handle movement,
90sdeg body rotation, 1m body movement,
must happen in 1sec, 1/4 accelerate, 1/4 decelerate, 2/4 Max speed.

## Start with zornhau, make all HEMA moves

Moves have stages
Do the move that has the closest stage 0 positioning (based on weapon position)

## make itemized weapons

pickup (only if object is almost still and close)
drop
throw
loose (when it is too far drop it, as you were disarmed)

## do parkour, climbing, jumping, platforming

max_movement speed/acceleration/force become vectors
leg becomes more raycasts, take shortest

## refactor physics

reenable run on separate thread, watch out for some reasons if enabled godot physics get torso orientation wrong
use rapier physics engine, watch out, angular controller seems to not work with it
Forces on weapon on position ZERO (handle)
Optionally Redo the torque forces for weapon (calculate the force to apply from handle)

## Make the rigidbodymultiplyaersynchornizer more advanced with rpc and timestamp interpolation or replay

inspiration https://gafferongames.com/
inspiration https://github.com/albertok/godot-rocket-league
inspiration https://gitlab.com/snopek-games/godot-rollback-netcode
do deterministic replay networking both client and server with rapier

## Make game unique visual style

watercolor + ink borders

Tonemap/gradientmap Verso palette Chiara leggermente desaturata
Contaminazione colori vicini leak
bordi più saturi scuri
Texture leggermente saturante sui colori
Texture carta

Chiedi più effetti a chatgpt

## Visual Effects checklist

1. [ ] Color Grading / Tone Mapping
2. [ ] Lighting Color / Temperature
3. [ ] Bloom
4. [ ] Ambient Occlusion (SSAO, HBAO, GTAO)
5. [ ] Anti-Aliasing (FXAA, TAA, MSAA etc.)
6. [ ] Time of Day / Sun Position
7. [ ] Depth of Field
8. [ ] Motion Blur
9. [ ] Fog / Atmospheric Haze
10. [ ] Vignette
11. [ ] Screen Space Reflections (SSR)
12. [ ] Skybox / HDRI Environment Maps
13. [ ] Film Grain / Noise
14. [ ] Shadow Intensity & Softness
15. [ ] Cel Shading / Toon Shading
16. [ ] Chromatic Aberration
17. [ ] Outlines / Edge Detection
18. [ ] Lens Flare
19. [ ] HDR / Exposure Control
20. [ ] Posterization / Limited Palette Filtering
21. [ ] Gradient Maps / Gradient Shading
22. [ ] Rim Lighting / Silhouetting
23. [ ] Light Shafts / God Rays
24. [ ] Lens Distortion
25. [ ] Halftone / Comic Screen Effects
26. [ ] Weather Particles (rain, snow, dust)
27. [ ] Pixelation / Low-res Blocky Filters
28. [ ] Kuwahara / Painterly Filters
29. [ ] Shadowing Enhancements (contact shadows, RT shadows)
30. [ ] Glare / Glint
31. [ ] Brush Stroke / Hatching / Cross-hatch
32. [ ] Stylized Glow / Exaggerated Bloom
33. [ ] Stylized Fog / Mist (flat-colored, graphic)
34. [ ] Subsurface Scattering Blur (used as effect layer)
35. [ ] Speed Lines / Smear Lines
36. [ ] Cartoonish Particles (fire, smoke, magic FX)
37. [ ] Camera Lens Choice (focal length, tilt-shift)
38. [ ] Material Roughness / Reflectivity Tweaks
39. [ ] Composition / Framing
