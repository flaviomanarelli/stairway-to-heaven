--!strict
-- Som leve de coleta. Varios tocadores permitem coletas seguidas sem cortar o som anterior.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Config = require(ReplicatedStorage.Shared.Data.Config)

local PLAYER_COUNT = 4

local PickupSound = {}

local feedback = Config.PickupFeedback
local players: { AudioPlayer } = {}
local nextPlayer = 1
local streak = 0
local lastPlayedAt = -math.huge

function PickupSound.start()
	local folder = Instance.new("Folder")
	folder.Name = "PickupSound"
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = folder
	for _ = 1, PLAYER_COUNT do
		local player = Instance.new("AudioPlayer")
		player.Asset = feedback.sound
		player.Volume = feedback.volume
		player.Parent = folder
		local wire = Instance.new("Wire")
		wire.SourceInstance = player
		wire.TargetInstance = output
		wire.Parent = player
		table.insert(players, player)
	end
	folder.Parent = SoundService
end

function PickupSound.play()
	local now = os.clock()
	local continues = now - lastPlayedAt <= feedback.streakSeconds
	streak = if continues then math.min(streak + 1, feedback.maxPitchSteps) else 0
	lastPlayedAt = now

	local player = players[nextPlayer]
	nextPlayer = nextPlayer % #players + 1
	player.PlaybackSpeed = feedback.basePitch + feedback.pitchStep * streak
	player.TimePosition = 0
	player:Play()
end

return PickupSound
