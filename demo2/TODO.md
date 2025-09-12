# dev roadmap

## make max speed for linear controller a vector 3

## add torso velocity to max linear speed of weapon controller

## fix angularrotationconroller formula

## refactor game speed
Base movement speed and acceleration based on zornhau, 180deg sword rotation (90h+90v), 1 meter sword handle movement, 90sdeg body rotation, 1m body movement, must happen in 1sec, 1/4 accelerate, 1/4 decelerate, 2/4 Max speed. The sword force for movement and rotation is relative to the body, but add body speed mass over so if sword is still respect to body the sword pushes with whole body force. So sword actual speed is based relative to the body 

## refactor physics
Apply angular velocity from torso to weapon
Forces on weapon on position ZERO (handle)
Optionally Redo the torque forces for weapon (calculate the force to apply from handle)
Move sword as lever from body, move body as lever from geound

## Start with zornhau, make all HEMA moves
Moves have stages
Do the move that has the closest stage 0 positioning (based on weapon position, maybe on head_camera)
Make the stages so you don't hit yourself

## Make the rigidbodymultiplyaersynchornizer more advanced with rpc and timestamp interpolation or replay
inspiration https://gafferongames.com/
inspiration https://github.com/albertok/godot-rocket-league
inspiration https://gitlab.com/snopek-games/godot-rollback-netcode
do deterministic replay networking both client and server with rapier

## lock on system
- toggle lock on with right stick
- lock-on yes
	- point camera to the nearest player
	- with analog stick change targeted enemy

## make stamina system
- make stamina indicator
- Make force reserve system, especially for initial horizontal movement initial acceleration
- Subtract energy for horizontal movement from used vertical movement

## make itemized weapons
pickup (only if object is almost still and close)
drop
throw
loose (when it is too far drop it, as you were disarmed)

## do parkour, climbing, jumping, platforming
max_movement speed/acceleration/force become vectors
leg becomes more raycasts, take shortest
