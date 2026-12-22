local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

pcall(function()
	settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)

pcall(function()
	if setfpscap then setfpscap(120) end
end)

Lighting.GlobalShadows = false
Lighting.FogEnd = 9e9
Lighting.Brightness = 1
pcall(function() Lighting.EnvironmentSpecularScale = 0 end)
pcall(function() Lighting.EnvironmentDiffuseScale = 0 end)

for _, v in ipairs(Lighting:GetDescendants()) do
	if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Clouds") then
		v:Destroy()
	end
end

local function cleanPart(obj)
	if obj:IsA("BasePart") then
		obj.Material = Enum.Material.SmoothPlastic
		obj.Reflectance = 0
		obj.CastShadow = false
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		obj:Destroy()
	elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") then
		obj.Enabled = false
	end
end

for _, v in ipairs(Workspace:GetDescendants()) do
	pcall(cleanPart, v)
end

Workspace.DescendantAdded:Connect(function(v)
	pcall(cleanPart, v)
end)

pcall(function()
	Workspace.Terrain.WaterWaveSize = 0
	Workspace.Terrain.WaterWaveSpeed = 0
	Workspace.Terrain.WaterReflectance = 0
	Workspace.Terrain.WaterTransparency = 1
end)
