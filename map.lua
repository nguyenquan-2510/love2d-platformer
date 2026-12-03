local STI = require("sti")

local Coin = require("coin")
local Spike = require("spike")
local Stone = require("stone")
local Enemy = require("enemy")
local Player = require("player")

local Map = {}

function Map:load()
	self.currentLevel = 1
	World = love.physics.newWorld(0, 2000)
	World:setCallbacks(beginContact, endContact)
	self:init()
end

function Map:next()
	self:clean()
	self.currentLevel = self.currentLevel + 1
	self:init()
	Player:resetPosition()
end

function Map:init()
	self.level = STI("map/" .. self.currentLevel .. ".lua", { "box2d" })
	self.solidLayer = self.level.layers.solid
	self.entityLayer = self.level.layers.entity
	self.groundLayer = self.level.layers.ground
	-- self.solidLayer.visible = false
	-- self.entityLayer.visible = false
	MapWidth = self.groundLayer.width * 16

	self.level:box2d_init(World)
	self:spawnEntities()
end

function Map:update(dt)
	if Player.x > MapWidth - 16 then
		self:next()
	end
end

function Map:clean()
	self.level:box2d_removeLayer("solid")
	Coin.removeAll()
	Enemy.removeAll()
	Stone.removeAll()
	Spike.removeAll()
end

function Map:spawnEntities()
	for i, obj in ipairs(self.entityLayer.objects) do
		if obj.type == "spike" then
			Spike.new(obj.x + obj.width / 2, obj.y + obj.height / 2)
		elseif obj.type == "stone" then
			Stone.new(obj.x + obj.width / 2, obj.y + obj.height / 2)
		elseif obj.type == "coin" then
			Coin.new(obj.x + obj.width / 2, obj.y + obj.height / 2)
		elseif obj.type == "enemy" then
			Enemy.new(obj.x + obj.width / 2, obj.y + obj.height / 2)
		end
	end
end
return Map
