local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local MovementFolder = ReplicatedStorage:WaitForChild("Movement")
local MovementConfiguration = require(MovementFolder:WaitForChild("MovementConfiguration"))
local MovementMath = require(MovementFolder:WaitForChild("MovementMath"))

local PlayerScripts = Player:WaitForChild("PlayerScripts")
local PlayerModule = require(PlayerScripts:WaitForChild("PlayerModule"))
local Controls = PlayerModule:GetControls()

local MovementKeys = {
	[Enum.KeyCode.W] = "Forward",
	[Enum.KeyCode.A] = "Left",
	[Enum.KeyCode.S] = "Backward",
	[Enum.KeyCode.D] = "Right",
}

local InputState = {
	Forward = false,
	Left = false,
	Backward = false,
	Right = false,
	JumpHeld = false,
}

local JumpBufferExpiresAt = 0
local CharacterConnection

Controls:Disable()

UserInputService.InputBegan:Connect(function(Input, GameProcessed)
	if GameProcessed then
		return
	end

	local MovementKey = MovementKeys[Input.KeyCode]

	if MovementKey then
		InputState[MovementKey] = true
	elseif Input.KeyCode == Enum.KeyCode.Space then
		InputState.JumpHeld = true
		JumpBufferExpiresAt = os.clock() + MovementConfiguration.Jump.BufferTime
	end
end)

UserInputService.InputEnded:Connect(function(Input)
	local MovementKey = MovementKeys[Input.KeyCode]

	if MovementKey then
		InputState[MovementKey] = false
	elseif Input.KeyCode == Enum.KeyCode.Space then
		InputState.JumpHeld = false
	end
end)

UserInputService.WindowFocusReleased:Connect(function()
	for Key in pairs(InputState) do
		InputState[Key] = false
	end
end)

local function GetWishMovement(RootPart)
	local Camera = workspace.CurrentCamera

	if not Camera then
		return Vector3.zero, 0
	end

	local Forward = Vector3.new(Camera.CFrame.LookVector.X, 0, Camera.CFrame.LookVector.Z)

	if Forward.Magnitude <= 0.001 then
		Forward = Vector3.new(RootPart.CFrame.LookVector.X, 0, RootPart.CFrame.LookVector.Z)
	end

	Forward = Forward.Unit

	local Right = Vector3.new(-Forward.Z, 0, Forward.X)
	local MoveX = (InputState.Right and 1 or 0) - (InputState.Left and 1 or 0)
	local MoveZ = (InputState.Forward and 1 or 0) - (InputState.Backward and 1 or 0)
	local InputVector = Right * MoveX + Forward * MoveZ
	local InputMagnitude = math.min(InputVector.Magnitude, 1)

	if InputMagnitude <= 0 then
		return Vector3.zero, 0
	end

	return InputVector.Unit, InputMagnitude
end

local function SetupCharacter(Character)
	if CharacterConnection then
		CharacterConnection:Disconnect()
		CharacterConnection = nil
	end

	local Humanoid = Character:WaitForChild("Humanoid")
	local RootPart = Character:WaitForChild("HumanoidRootPart")

	Humanoid.WalkSpeed = 0
	Humanoid.UseJumpPower = true
	Humanoid.JumpPower = 0
	Humanoid.AutoRotate = false

	JumpBufferExpiresAt = 0

	local JumpedThisGroundContact = false

	CharacterConnection = RunService.PreSimulation:Connect(function(DeltaTime)
		if Humanoid.Health <= 0 or not RootPart.Parent then
			return
		end

		local Velocity = RootPart.AssemblyLinearVelocity
		local HorizontalVelocity = Vector3.new(Velocity.X, 0, Velocity.Z)
		local WishDirection, InputMagnitude = GetWishMovement(RootPart)
		local IsGrounded = Humanoid.FloorMaterial ~= Enum.Material.Air

		Humanoid:Move(WishDirection * InputMagnitude, false)

		if InputMagnitude > 0 then
			local TargetCFrame = CFrame.lookAt(
				RootPart.Position,
				RootPart.Position + WishDirection
			)
			local RotationAlpha = 1 - math.exp(
				-MovementConfiguration.Character.RotationResponsiveness * DeltaTime
			)

			RootPart.CFrame = RootPart.CFrame:Lerp(TargetCFrame, RotationAlpha)
		end

		if IsGrounded then
			HorizontalVelocity = MovementMath.ApplyFriction(
				HorizontalVelocity,
				MovementConfiguration.Ground.Friction,
				MovementConfiguration.Ground.StopSpeed,
				DeltaTime
			)

			HorizontalVelocity = MovementMath.Accelerate(
				HorizontalVelocity,
				WishDirection,
				MovementConfiguration.Ground.MaxWishSpeed * InputMagnitude,
				MovementConfiguration.Ground.Acceleration,
				DeltaTime
			)
		else
			JumpedThisGroundContact = false

			HorizontalVelocity = MovementMath.Accelerate(
				HorizontalVelocity,
				WishDirection,
				MovementConfiguration.Air.MaxWishSpeed * InputMagnitude,
				MovementConfiguration.Air.Acceleration,
				DeltaTime
			)
		end

		local VerticalVelocity = Velocity.Y
		local HasBufferedJump = os.clock() <= JumpBufferExpiresAt
		local CanAutoBhop = MovementConfiguration.Jump.AutoBhop and InputState.JumpHeld

		if IsGrounded and not JumpedThisGroundContact and (HasBufferedJump or CanAutoBhop) then
			VerticalVelocity = MovementConfiguration.Jump.Velocity
			JumpedThisGroundContact = true
			JumpBufferExpiresAt = 0
			Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end

		RootPart.AssemblyLinearVelocity = Vector3.new(
			HorizontalVelocity.X,
			VerticalVelocity,
			HorizontalVelocity.Z
		)
	end)
end

Player.CharacterAdded:Connect(SetupCharacter)

if Player.Character then
	task.spawn(SetupCharacter, Player.Character)
end
