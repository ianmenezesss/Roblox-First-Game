-- No Roblox, esta pasta vira um ModuleScript "Questions" com um filho por tema.
-- Para criar um tema novo, basta adicionar outro arquivo .lua aqui no mesmo formato.

local themes = {}
local children = script:GetChildren()
table.sort(children, function(a, b)
	return a.Name < b.Name
end)
for _, child in ipairs(children) do
	if child:IsA("ModuleScript") then
		table.insert(themes, require(child))
	end
end
return themes
