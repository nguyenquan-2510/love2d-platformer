local Stone = {}
Stone.__index = Stone

local ActiveStones = {}

function Stone.new(x, y)
	local obj = setmetatable({}, Stone)
	obj.x = x
	obj.y = y
	obj.r = 0
	obj.img = love.graphics.newImage("assets/stone.png")
	obj.width = obj.img:getWidth()
	obj.height = obj.img:getHeight()

	obj.physics = {}
	obj.physics.body = love.physics.newBody(World, obj.x, obj.y, "dynamic")
	obj.physics.shape = love.physics.newRectangleShape(obj.width, obj.height)
	obj.physics.fixture = love.physics.newFixture(obj.physics.body, obj.physics.shape)
	obj.physics.body:setMass(25)

	table.insert(ActiveStones, obj)
end

function Stone:update(dt)
	self:syncPhysics(dt)
end

function Stone.removeAll()
	for i, v in ipairs(ActiveStones) do
		v.physics.body:destroy()
	end
	ActiveStones = {}
end

function Stone:syncPhysics(dt)
	self.x, self.y = self.physics.body:getPosition()
	self.r = self.physics.body:getAngle()
end

function Stone:draw()
	love.graphics.draw(self.img, self.x, self.y, self.r, self.scaleX, 1, self.width / 2, self.height / 2)
end

function Stone.updateAll(dt)
	for i, stone in ipairs(ActiveStones) do
		stone:update(dt)
	end
end

function Stone.drawAll()
	for i, stone in ipairs(ActiveStones) do
		stone:draw()
	end
end

return Stone
