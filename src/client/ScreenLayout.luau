--!strict
-- Formato da tela: baixa no celular deitado, estreita no celular em pe.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Data.Config)

local ScreenLayout = {}

function ScreenLayout.isLow(): boolean
	local size = Workspace.CurrentCamera.ViewportSize
	return size.Y < Config.Screen.lowHeight and size.X > size.Y
end

function ScreenLayout.isNarrow(): boolean
	local size = Workspace.CurrentCamera.ViewportSize
	return size.X < size.Y
end

-- Chama agora e sempre que a tela mudar, como ao girar o celular
function ScreenLayout.watch(callback: () -> ())
	callback()
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(callback)
end

return ScreenLayout
