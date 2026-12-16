local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local MovementFolder = ReplicatedStorage:WaitForChild("Movement")
local MovementConfiguration = require(MovementFolder:WaitForChild("MovementConfiguration"))
local MovementMath = require(MovementFolder:WaitForChild("MovementMath"))

local STRAFE_FORWARD_TOLERANCE = 0.15
local MINIMUM_STRAFE_INPUT = 0.1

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

		local MoveDirection = Humanoid.MoveDirection
		local WishDirection = Vector3.new(MoveDirection.X, 0, MoveDirection.Z)

		if WishDirection.Magnitude <= 0.001 then
			return
		end

		local Camera = Workspace.CurrentCamera
		if not Camera then
			return
		end

		local CameraForward = Vector3.new(Camera.CFrame.LookVector.X, 0, Camera.CFrame.LookVector.Z)
		if CameraForward.Magnitude <= 0.001 then
			return
		end

		CameraForward = CameraForward.Unit
		local CameraRight = Vector3.new(-CameraForward.Z, 0, CameraForward.X)

		WishDirection = WishDirection.Unit

		local ForwardInput = math.abs(WishDirection:Dot(CameraForward))
		local StrafeInput = math.abs(WishDirection:Dot(CameraRight))

		if ForwardInput > STRAFE_FORWARD_TOLERANCE or StrafeInput < MINIMUM_STRAFE_INPUT then
			return
		end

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
