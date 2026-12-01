local STI = require("sti")
love.graphics.setDefaultFilter("nearest", "nearest")

local Player = require("player")
local Coin = require("coin")
local Spike = require("spike")
local GUI = require("gui")
local Camera = require("camera")
local Stone = require("stone")

function love.load()
	Map = STI("map/1.lua", { "box2d" })
	World = love.physics.newWorld(0, 2000)
	World:setCallbacks(beginContact, endContact)

	Map:box2d_init(World)
	-- Map.layers.solid.visible = false
	background = love.graphics.newImage("assets/background.png")

	MapWidth = Map.layers.ground.width * 16

	GUI:load()
	Player:load()
	Coin.new(200, 100)
	Coin.new(300, 130)
	Coin.new(400, 160)
	Coin.new(500, 120)
	Stone.new(500, 50)
	Spike.new(300, 200)
end

function love.update(dt)
	World:update(dt)
	Player:update(dt)
	Coin.updateAll(dt)
	Spike.updateAll(dt)
	Stone.updateAll(dt)
	GUI:update(dt)
	Camera:setPosition(Player.x, 0)
end

function love.draw()
	love.graphics.draw(background)
	Map:draw(-Camera.x, -Camera.y, Camera.scale, Camera.scale)

	Camera:apply()

	Player:draw()
	Coin.drawAll()
	Spike.drawAll()
	Stone.drawAll()

	Camera:clear()

	GUI:draw()
end

function love.keypressed(key)
	Player:jump(key)
end

function beginContact(a, b, collision)
	if Coin.beginContact(a, b, collision) then
		return
	end
	if Spike.beginContact(a, b, collision) then
		return
	end

	Player:beginContact(a, b, collision)
end

function endContact(a, b, collision)
	Player:endContact(a, b, collision)
end
