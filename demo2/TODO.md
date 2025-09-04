# dev roadmap

## Particles for hit with weapon (bigger for more damage)

## Make health indicator

## apply damage

## Make totla_wieght = body weight + equipment weight export getter

## Apply forces with mass quipment but force limit by body weight

## fix multpylaer keyboard commands

## Make the rigidbodymultiplyaersynchornizer more advanced with rpc and timestamp interpolation

## add body position and rotation change for attacks
commands.position - position to move torso
commands.can_run - if movement should take priority over position (set by attack phases, usally phase 1)

## make stamina indicator

## Make force reserve system, especially for initial horizontal movement initial acceleration

## Subtract energy for horizontal movement from used vertical movement

## Rotate torso based on compound inertia

## make itemized weapons

pickup (only if object is almost still and close)
drop
throw
loose (when it is too far drop it, as you were disarmed)

## do parkour, climbing, jumping, platforming
max_movement speed/acceleration/force become vectors
leg becomes more raycasts, take shortest
