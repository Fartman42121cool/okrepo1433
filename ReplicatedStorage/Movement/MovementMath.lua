local MovementMath = {}

function MovementMath.ApplyFriction(Velocity, Friction, StopSpeed, DeltaTime)
	local Speed = Velocity.Magnitude

	if Speed <= 0 then
		return Vector3.zero
	end

	local Control = math.max(Speed, StopSpeed)
	local Drop = Control * Friction * DeltaTime
	local NewSpeed = math.max(Speed - Drop, 0)

	return Velocity * (NewSpeed / Speed)
end

function MovementMath.Accelerate(Velocity, WishDirection, WishSpeed, Acceleration, DeltaTime)
	if WishSpeed <= 0 or WishDirection.Magnitude <= 0 then
		return Velocity
	end

	local CurrentSpeed = Velocity:Dot(WishDirection)
	local AddSpeed = WishSpeed - CurrentSpeed

	if AddSpeed <= 0 then
		return Velocity
	end

	local AccelerationSpeed = math.min(Acceleration * WishSpeed * DeltaTime, AddSpeed)

	return Velocity + WishDirection * AccelerationSpeed
end

return MovementMath
