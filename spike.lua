local Player = require("player")

local Spike = {}
Spike.__index = Spike

local ActiveSpikes = {}

function Spike.new(x, y)
	local obj = setmetatable({}, Spike)
	obj.x = x
	obj.y = y
	obj.img = love.graphics.newImage("assets/spike.png")
	obj.width = obj.img:getWidth()
	obj.height = obj.img:getHeight()
	obj.damage = 1

	obj.physics = {}
	obj.physics.body = love.physics.newBody(World, obj.x, obj.y, "static")
	obj.physics.shape = love.physics.newRectangleShape(obj.width, obj.height)
	obj.physics.fixture = love.physics.newFixture(obj.physics.body, obj.physics.shape)
	obj.physics.fixture:setSensor(true)

	table.insert(ActiveSpikes, obj)
end

function Spike.removeAll()
	for i, v in ipairs(ActiveSpikes) do
		v.physics.body:destroy()
	end
	ActiveSpikes = {}
end

function Spike.beginContact(a, b, collision)
	for i, spike in ipairs(ActiveSpikes) do
		if a == spike.physics.fixture or b == spike.physics.fixture then
			if a == Player.physics.fixture or b == Player.physics.fixture then
				Player:takeDamage(spike.damage)
				return true
			end
		end
	end
end

function Spike:endContact(a, b, collision) end

function Spike:update(dt) end
function Spike:draw()
	love.graphics.draw(self.img, self.x, self.y, 0, self.scaleX, 1, self.width / 2, self.height / 2)
end

function Spike.updateAll(dt)
	for i, coin in ipairs(ActiveSpikes) do
		coin:update(dt)
	end
end

function Spike.drawAll()
	for i, coin in ipairs(ActiveSpikes) do
		coin:draw()
	end
end
return Spike
