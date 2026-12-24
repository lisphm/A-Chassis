# Wheel Alignment
Pertains to this code segment inside `A-Chassis Tune`:
```lua
--[[Wheel Alignment]]
	--[Values are in degrees]
	Tune.FCamber		= -1.2
	Tune.RCamber		= -0.8
	Tune.FCaster		= 4
	Tune.RCaster		= 0
	Tune.FToe		= 0
	Tune.RToe		= 0
```
Table of Contents:
- [FCamber/RCamber](../main/Tuning-Manual/Wheel-Alignment.md#fcamberrcamber)
- [FCaster/RCaster](../main/Tuning-Manual/Wheel-Alignment.md#fcasterrcaster)
- [FToe/RToe](../main/Tuning-Manual/Wheel-Alignment.md#ftoertoe)


# FCamber/RCamber
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Degrees](https://badgen.net/static/Unit/Degrees/blue "This value is in degrees.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
<img width="319" height="215" alt="image" src="https://github.com/user-attachments/assets/1c72950e-cdbb-4b38-b895-23c73e7fbaab" align="right" />

`FCamber` and `RCamber` change the "tilt" of the wheels toward or away from the vehicle. In this example, I set `FCamber` and `RCamber` to -10.2 and 10.8, respectively. 

`FCamber` affects all of the front wheels, in this case the pair. `RCamber` affects all of the rear wheels in the same way. 

Negative camber values will give that "stanced" look and is recommended for 99% of use cases. 

Positive camber values will yield an unstable look.

Camber allows a vehicle more grip when cornering. As the vehicle leans to one side, 
the wheels on that side will naturally tilt along with the body roll of the vehicle. 
We can take advantage of this behavior by employing negative camber. 
When cornering, the contact patch of the tire against the ground increases, increasing cornering grip.

<img width="300" height="200" alt="image" src="https://github.com/user-attachments/assets/07dcc246-17dd-4929-811a-033e1aca9a46" align="right" />
The disadvantage of camber is that part of the tire will experience more wear on one side.
In the case of negative camber, the side of the tire toward the center of the car will experience more wear.
Additionally, when building vehicles designed for drag-racing, any camber is disadvantageous. Since the
vehicle will only go in one direction, straight-line speed is the top priority, not cornering performance.

# FCaster/RCaster
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Degrees](https://badgen.net/static/Unit/Degrees/blue "This value is in degrees.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
<img width="592" height="309" alt="image" src="https://github.com/user-attachments/assets/0d1c6f34-82ed-47ef-8e9e-18584302673a" align="right"/>

`FCaster` and `RCaster` affect the "tilt" of the wheels when steering. In this image, I set `FCaster` to 20.

Most vehicles have positive caster on the front wheels. This helps with steering stability and auto-centering when driving.

Vehicles should only have a few degrees of caster, usually around 3-5. Although caster can make steering feel heavier,
power steering easily mitigates that. The real issue is with understeer, as caster can decrease the contact patch
of the tire when cornering.

# FToe/RToe
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Degrees](https://badgen.net/static/Unit/Degrees/blue "This value is in degrees.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
<img width="329" height="390" alt="image" src="https://github.com/user-attachments/assets/86a14ba1-31ba-47bc-a156-441cd784b177" align="right" />

Toe affects how much the wheels are turned out or in. Toe out is when the front of the tire is directed away from the center of the vehicle, while toe in is the opposite.
Negative toe is toe out and positive toe is toe in. In this example, I set `FToe` to -10 and `RToe` to 10.

Toe in (positive) is commonly used in road vehicles to provide better straight-line stability. On the flip side of this, steering response is reduced. 
In race cars, toe out (negative) on the front wheels is used to increase steering response, as it can reduce tire scrub.

Toe in or no toe is almost always applied to the rear wheels. Toe out on the rear wheels decreases stability by an extreme amount.

Too much toe greatly increases tire wear. Due to Roblox's collision system, A-Chassis also becomes more unstable.
It is recommended that you use up to 2 degrees of toe, however for best chassis performance, use 0 degrees.
