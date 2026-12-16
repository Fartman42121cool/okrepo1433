local MovementConfiguration = {
	Ground = {
		Acceleration = 14,
		Friction = 5,
		StopSpeed = 8,
		MaxWishSpeed = 24,
	},

	Air = {
		Acceleration = 18,
		MaxWishSpeed = 30,
	},

	Jump = {
		Velocity = 50,
		BufferTime = 0.1,
		AutoBhop = false,
	},

	Character = {
		RotationResponsiveness = 12,
	},
}

return MovementConfiguration
