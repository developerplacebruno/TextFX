local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local SFX = require(script.Parent.SFX)

type Sound = { soundId: string, args: SFX.ARGS }

local connections: { [TextLabel]: RBXScriptConnection } = {}
local values: { [TextLabel]: number } = {}

local TextFX = {}

function TextFX.Counting(
	textLabel: TextLabel,
	number: number,
	args: {
		duration: number?,
		easingDirection: Enum.EasingDirection?,
		easingStyle: Enum.EasingStyle?,
		prefix: string?,
		suffix: string?,
		format: ((number) -> string)?,
		sound: Sound?,
	}?
)
	local duration = 1 / ((args and args.duration) or 0.5) -- multiplication is faster for the CPU
	local easingDirection = (args and args.easingDirection) or Enum.EasingDirection.InOut
	local easingStyle = (args and args.easingStyle) or Enum.EasingStyle.Quad
	local prefix = (args and args.prefix) or ""
	local suffix = (args and args.suffix) or ""
	local format = (args and args.format) or tostring
	local sound = (args and args.sound) or nil

	local elapsed = 0
	local lastValue = 0
	local startValue = values[textLabel] or 0

	if connections[textLabel] then
		connections[textLabel]:Disconnect()
	end

	connections[textLabel] = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt

		local alpha = elapsed * duration
		local easedAlpha = TweenService:GetValue(elapsed * duration, easingStyle, easingDirection)
		local value = math.round(startValue + (number - startValue) * easedAlpha)

		values[textLabel] = value
		textLabel.Text = prefix .. format(value) .. suffix

		if sound and value > lastValue then
			lastValue = value
			SFX.Play(sound.soundId, sound.args)
		end

		if alpha >= 1 then
			connections[textLabel]:Disconnect()
			connections[textLabel] = nil
		end
	end)
end

function TextFX.Typewriter(
	textLabel: TextLabel,
	text: string,
	args: {
		duration: number?,
		easingDirection: Enum.EasingDirection?,
		easingStyle: Enum.EasingStyle?,
		sound: Sound?,
	}?
)
	local duration = 1 / ((args and args.duration) or 0.5) -- multiplication is faster for the CPU
	local easingDirection = (args and args.easingDirection) or Enum.EasingDirection.InOut
	local easingStyle = (args and args.easingStyle) or Enum.EasingStyle.Quad
	local sound = (args and args.sound) or nil

	if connections[textLabel] then
		connections[textLabel]:Disconnect()
	end

	textLabel.Text = ""

	local elapsed = 0
	local lastValue = 0
	local total = #text

	connections[textLabel] = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt

		local alpha = elapsed * duration
		local easedAlpha = TweenService:GetValue(alpha, easingStyle, easingDirection)
		local value = math.round(total * easedAlpha)

		textLabel.Text = string.sub(text, 1, value)

		if sound and value > lastValue then
			lastValue = value
			SFX.Play(sound.soundId, sound.args)
		end

		if alpha >= 1 then
			connections[textLabel]:Disconnect()
			connections[textLabel] = nil
		end
	end)
end

return TextFX
