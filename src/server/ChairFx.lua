-- Pinta a cadeira de uma mesa com a cadeira equipada do jogador (cor, material e efeitos).

local ChairFx = {}

local rainbowSeats = {} -- [seat] = true

local function clearFx(seat)
	for _, child in ipairs(seat:GetChildren()) do
		if child.Name == "ChairFx" then
			child:Destroy()
		end
	end
	rainbowSeats[seat] = nil
end

local function emitter(seat, props)
	local e = Instance.new("ParticleEmitter")
	e.Name = "ChairFx"
	e.LightEmission = 1
	e.Lifetime = NumberRange.new(1, 2)
	e.SpreadAngle = Vector2.new(180, 180)
	for key, value in pairs(props) do
		e[key] = value
	end
	e.Parent = seat
	return e
end

local function addEffect(seat, item)
	local c = Color3.fromRGB(item.color[1], item.color[2], item.color[3])
	if item.effect == "sparkle" then
		emitter(seat, {
			Color = ColorSequence.new(Color3.new(1, 1, 1), c),
			Rate = 8,
			Speed = NumberRange.new(1, 2),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) }),
		})
	elseif item.effect == "fire" then
		emitter(seat, {
			Color = ColorSequence.new(Color3.fromRGB(255, 220, 80), Color3.fromRGB(255, 60, 0)),
			Rate = 25,
			Speed = NumberRange.new(2, 4),
			SpreadAngle = Vector2.new(15, 15),
			EmissionDirection = Enum.NormalId.Top,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 0) }),
		})
	elseif item.effect == "stars" then
		emitter(seat, {
			Color = ColorSequence.new(c, Color3.new(1, 1, 1)),
			Rate = 12,
			Speed = NumberRange.new(0.5, 1.5),
			Lifetime = NumberRange.new(2, 3),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) }),
		})
	elseif item.effect == "rainbow" then
		rainbowSeats[seat] = true
		emitter(seat, {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 120, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255)),
			}),
			Rate = 15,
			Speed = NumberRange.new(1, 3),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) }),
		})
	end
	if item.material == "Neon" or item.effect then
		local l = Instance.new("PointLight")
		l.Name = "ChairFx"
		l.Color = c
		l.Range = 8
		l.Brightness = 1.5
		l.Parent = seat
	end
end

-- item = cosmético equipado (ou nil para voltar ao padrão)
function ChairFx.paint(seat, item)
	clearFx(seat)
	if item then
		seat.Color = Color3.fromRGB(item.color[1], item.color[2], item.color[3])
		seat.Material = item.material and Enum.Material[item.material] or Enum.Material.SmoothPlastic
		addEffect(seat, item)
	else
		seat.Color = seat:GetAttribute("DefaultColor") or seat.Color
		seat.Material = seat:GetAttribute("DefaultMaterial") and Enum.Material[seat:GetAttribute("DefaultMaterial")] or Enum.Material.SmoothPlastic
	end
end

task.spawn(function()
	local hue = 0
	while true do
		task.wait(0.1)
		hue = (hue + 0.02) % 1
		for seat in pairs(rainbowSeats) do
			if seat.Parent then
				seat.Color = Color3.fromHSV(hue, 0.9, 1)
			else
				rainbowSeats[seat] = nil
			end
		end
	end
end)

return ChairFx
