local MovementConfiguration = {
	Ground = {
		Acceleration = 10,
		Friction = 6,
		StopSpeed = 8,
		MaxWishSpeed = 16,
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
}

return MovementConfiguration
