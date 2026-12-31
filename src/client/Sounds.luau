--!strict
-- Sons provisorios. Cada som tem varios tocadores, para sons seguidos nao se cortarem.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Config = require(ReplicatedStorage.Shared.Data.Config)

local PLAYER_COUNT = 4

local Sounds = {}

type Voice = { players: { AudioPlayer }, next: number, volume: number }

local rules = Config.Sounds
local voices: { [string]: Voice } = {}
local streak = 0
local lastPickupAt = -math.huge

local function addVoice(
	name: string,
	asset: string,
	volume: number,
	folder: Folder,
	output: Instance
)
	local voice: Voice = { players = {}, next = 1, volume = volume }
	for _ = 1, PLAYER_COUNT do
		local player = Instance.new("AudioPlayer")
		player.Name = name
		player.Asset = asset
		player.Volume = volume
		player.Parent = folder
		local wire = Instance.new("Wire")
		wire.SourceInstance = player
		wire.TargetInstance = output
		wire.Parent = player
		table.insert(voice.players, player)
	end
	voices[name] = voice
end

local function play(name: string, pitch: number, volumeScale: number)
	local voice = voices[name]
	local player = voice.players[voice.next]
	voice.next = voice.next % #voice.players + 1
	player.Volume = voice.volume * volumeScale
	player.PlaybackSpeed = pitch
	player.TimePosition = 0
	player:Play()
end

function Sounds.start()
	local folder = Instance.new("Folder")
	folder.Name = "GameSounds"
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = folder
	addVoice("Pickup", rules.pickup.asset, rules.pickup.volume, folder, output)
	addVoice("Step", rules.step.asset, rules.step.volume, folder, output)
	addVoice("Launch", rules.launch.asset, rules.launch.volume, folder, output)
	addVoice("Blast", rules.blast.asset, rules.blast.volume, folder, output)
	addVoice("Crack", rules.crack.asset, rules.crack.volume, folder, output)
	addVoice("Tick", rules.tick.asset, rules.tick.volume, folder, output)
	addVoice("Final", rules.final.asset, rules.final.volume, folder, output)
	addVoice("Flight", rules.flight.asset, rules.flight.volume, folder, output)
	folder.Parent = SoundService
end

-- O tom sobe em coletas seguidas, e as frutas raras tocam mais notas
function Sounds.pickup(kind: number)
	local now = os.clock()
	local continues = now - lastPickupAt <= rules.pickup.streakSeconds
	streak = if continues then math.min(streak + 1, rules.pickup.maxPitchSteps) else 0
	lastPickupAt = now
	local base = rules.pickup.basePitch + rules.pickup.pitchStep * streak
	for index, note in rules.pickup.notes[kind] do
		if index == 1 then
			play("Pickup", base * note, 1)
		else
			task.delay((index - 1) * rules.pickup.noteSeconds, play, "Pickup", base * note, 1)
		end
	end
end

-- `progress` vai de 0, no pe da escada, a 1, no topo
function Sounds.step(progress: number)
	local pitch = rules.step.bottomPitch * (rules.step.topPitch / rules.step.bottomPitch) ^ progress
	play("Step", pitch, 1)
end

function Sounds.launch()
	play("Launch", rules.launch.pitch, 1)
end

function Sounds.blast(scale: number, volumeScale: number)
	play("Blast", rules.blast.pitch / scale, volumeScale)
end

function Sounds.crack()
	play("Crack", rules.crack.pitch, 1)
end

-- `count` vai de 0 em diante
function Sounds.tick(count: number)
	play("Tick", rules.tick.pitch + rules.tick.pitchStep * count, 1)
end

function Sounds.finalBlast()
	for _, pitch in rules.final.pitches do
		play("Final", pitch, 1)
	end
end

function Sounds.flight()
	play("Flight", rules.flight.pitch, 1)
end

return Sounds
