# dev roadmap

## imporove player camera
autolcokon mechanic
rotate camera of walk direction

## continue moveset code

refactor was_there_recent_action, the game will have the rithm o body direction changes
aka steps, a step is max 1meter, max base_action_time, max target position distance
once  a step is completed the humanoid can change direction again
refactorboth human and react ai to this

maybe add ik bones on feet to show it

abbinare le mosse di modo che facciano anche parata delle altre
poses are chosen based on current pose
maybe make stages for attacks

## make equipment
generic joints on torso with physical pieces attached
itemized, pickup when walk nearby

## refactr all code to support slowmotion
check for delta, adjust with Engine.time_scale

## fix multiplayer

## fix web export

## multiple cameras with lerp between them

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

watercolor inspirations

https://www.bruteforcegame.com/post/watercolor-shader-devblog-13
https://cyangamedev.wordpress.com/2020/10/06/watercolour-shader-experiments/

edges:
- outline like ink/pencil
- color darkening nearby edges

paper effects:
- water, where a lot of water was, the pigment is less, looks cloudy
- fiber, grain, like a bump map for light shadows
- fiber/grain to tell how much pigment was absorbed
- fiber/grain if dry migh capture color only on the highest points, white otherwise
- fiber/grain bump map used as displacement for pigment (it slides on the hills)

color effects:
- pigment granulation, sometimes pigment accumulate in peckles
- slight hue shifting, like in illustration flat color surface has a hue shift let's say on height
- palette, map existing colors to a nice palette
- blotches, like thin layers of color spreading
- lighting, make stepped or softstepped ligting effect neutral color, light, dark, shadows, specular/metallic

from checklist:
- rim
- bloom
- vignette (inspire https://godotshaders.com/shader/vignette-with-reduced-banding-artifacts/)

## Visual Effects checklist

0. https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html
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
