local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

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

	Humanoid.WalkSpeed = MovementConfiguration.Ground.WalkSpeed
	Humanoid.UseJumpPower = true
	Humanoid.JumpPower = MovementConfiguration.Jump.Power
	Humanoid.AutoRotate = false

	CharacterConnection = RunService.PreSimulation:Connect(function(DeltaTime)
		if Humanoid.Health <= 0 or not RootPart.Parent then
			return
		end

		local MoveDirection = Humanoid.MoveDirection
		local WishDirection = Vector3.new(MoveDirection.X, 0, MoveDirection.Z)
		local HasMovementInput = WishDirection.Magnitude > 0.001

		if HasMovementInput then
			WishDirection = WishDirection.Unit

			local TargetCFrame = CFrame.lookAt(
				RootPart.Position,
				RootPart.Position + WishDirection
			)

			local RotationAlpha = 1 - math.exp(
				-MovementConfiguration.Character.RotationResponsiveness * DeltaTime
			)

			RootPart.CFrame = RootPart.CFrame:Lerp(TargetCFrame, RotationAlpha)
		end

		local IsGrounded = Humanoid.FloorMaterial ~= Enum.Material.Air

		if IsGrounded then
			return
		end

		Humanoid:Move(Vector3.zero, false)

		if not HasMovementInput then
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
