local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local MovementFolder = ReplicatedStorage:WaitForChild("Movement")
local MovementConfiguration = require(MovementFolder:WaitForChild("MovementConfiguration"))
local MovementMath = require(MovementFolder:WaitForChild("MovementMath"))

local CharacterConnection

local function SetupCharacter(Character)
	if CharacterConnection then
		CharacterConnection:Disconnect()
		CharacterConnection = nil
	end

	local Humanoid = Character:WaitForChild("Humanoid")
	local RootPart = Character:WaitForChild("HumanoidRootPart")

	Humanoid.AutoRotate = true

	CharacterConnection = RunService.PreSimulation:Connect(function(DeltaTime)
		if Humanoid.Health <= 0 or not RootPart.Parent then
			return
		end

		if Humanoid.FloorMaterial ~= Enum.Material.Air then
			return
		end

		local IsStrafing = UserInputService:IsKeyDown(Enum.KeyCode.A)
			or UserInputService:IsKeyDown(Enum.KeyCode.D)
		local IsMovingForwardOrBackward = UserInputService:IsKeyDown(Enum.KeyCode.W)
			or UserInputService:IsKeyDown(Enum.KeyCode.S)

		if not IsStrafing or IsMovingForwardOrBackward then
			return
		end

		local MoveDirection = Humanoid.MoveDirection
		local WishDirection = Vector3.new(MoveDirection.X, 0, MoveDirection.Z)

		if WishDirection.Magnitude <= 0.001 then
			return
		end

		WishDirection = WishDirection.Unit

		local Velocity = RootPart.AssemblyLinearVelocity
		local HorizontalVelocity = Vector3.new(Velocity.X, 0, Velocity.Z)

		HorizontalVelocity = MovementMath.Accelerate(
			HorizontalVelocity,
			WishDirection,
			MovementConfiguration.Air.MaxWishSpeed,
			MovementConfiguration.Air.Acceleration,
			DeltaTime
		)

		RootPart.AssemblyLinearVelocity = Vector3.new(
			HorizontalVelocity.X,
			Velocity.Y,
			HorizontalVelocity.Z
		)
	end)
end

Player.CharacterAdded:Connect(SetupCharacter)

if Player.Character then
	task.spawn(SetupCharacter, Player.Character)
end
