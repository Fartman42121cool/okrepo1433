local MovementMath = {}

function MovementMath.Accelerate(Velocity, WishDirection, WishSpeed, Acceleration, DeltaTime)
	if WishSpeed <= 0 or WishDirection.Magnitude <= 0 then
		return Velocity
	end

	local CurrentSpeed = Velocity:Dot(WishDirection)
	local AddSpeed = WishSpeed - CurrentSpeed

	if AddSpeed <= 0 then
		return Velocity
	end

	local AccelerationSpeed = math.min(
		Acceleration * WishSpeed * DeltaTime,
		AddSpeed
	)

	return Velocity + WishDirection * AccelerationSpeed
end

return MovementMath
