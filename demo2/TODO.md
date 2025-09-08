# dev roadmap

## Make health indicator

## Make longsword guard smaller

## add body position and rotation change for attacks
commands.position - position to move torso
commands.can_run - if movement should take priority over position (set by attack phases, usally phase 1)

# doublke check how physics work
Make experiments for physics like apply rmforce impulse same. Apply direction, apply to position, apply rotation
For phys controllers, account and counter external physical forces, calculate them by estimated next position/velocity, this accounts for pushing objects and contrasting gravity
For stopping velocity, make a check if engine correctly squares distance traveled under velocity

## refactor game speed
playtest, the player is moving too fst, faster than the sword
Scale down speeds of weapon and torso for a slower gameplay
Base movement speed and acceleration based on zornhau, 180deg sword rotation (90h+90v), 1 meter sword handle movement, 90sdeg body rotation, 1m body movement, must happen in 1sec, 1/4 accelerate, 1/4 decelerate, 2/4 Max speed. The sword force for movement and rotation is relative to the body, but add body speed mass over so if sword is still respect to body the sword pushes with whole body force. So sword actual speed is based relative to the body 

## refactor physics
Apply angular velocity from torso to weapon
Forces on weapon on position ZERO (handle)
Moves hase weapon position rotation, torso position (offset from current) rotation, head rotation (horizontal to gravity)
Apply forces with mass quipment but force limit by body weight
Redo the torque forces for weapon (calculate the force to apply from handle)
Move sword as lever from body, move body as lever from geound
Make totla_wieght = body weight + equipment weight export getter
Rotate torso based on compound inertia

## Start with zornhau, make all HEMA moves
Moves have stages
Do the move that has the closest stage 0 positioning (based on weapon position, maybe on head_camera)
Make the stages so you don't hit yourself

## fix multpylaer keyboard commands

## Make the rigidbodymultiplyaersynchornizer more advanced with rpc and timestamp interpolation

## lock on system
- toggle lock on with right stick
- lock-on yes
	- point camera to the nearest player
	- with analog stick change targeted enemy

## make stamina indicator

## Make force reserve system, especially for initial horizontal movement initial acceleration

## Subtract energy for horizontal movement from used vertical movement

## make itemized weapons
pickup (only if object is almost still and close)
drop
throw
loose (when it is too far drop it, as you were disarmed)

## do parkour, climbing, jumping, platforming
max_movement speed/acceleration/force become vectors
leg becomes more raycasts, take shortest
