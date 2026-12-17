-- Troca o visual de uma cadeira de mesa para a cadeira equipada do jogador
-- (modelo 3D do estilo, cores, material e efeitos). Sem cadeira equipada: cadeira de madeira.

local ChairBuilder = require(script.Parent.ChairBuilder)

local ChairFx = {}

function ChairFx.paint(seat, item)
	local old = seat:FindFirstChild("ChairDeco")
	if old then
		old:Destroy()
	end
	item = item or ChairBuilder.DEFAULT
	ChairBuilder.paintSeat(seat, item)
	ChairBuilder.build(item, seat.CFrame, seat:GetAttribute("Scale") or 1, seat)
end

return ChairFx
