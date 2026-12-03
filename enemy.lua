local Enemy = {}
Enemy.__index = Enemy

local Player = require("player")

local ActiveEnemys = {}

function Enemy.new(x, y)
	local obj = setmetatable({}, Enemy)
	obj.x = x
	obj.y = y
	obj.r = 0
	obj.offsetY = -8

	obj.animation = { timer = 0, rate = 0.1 }
	obj.animation.run = { total = 4, current = 1, img = Enemy.runAnim }
	obj.animation.walk = { total = 4, current = 1, img = Enemy.walkAnim }
	obj.animation.draw = obj.animation.walk.img[1]

	obj.damage = 1

	obj.speed = 100
	obj.speedMod = 1
	obj.xVel = obj.speed

	obj.state = "walk"
	obj.rageCounter = 0
	obj.rageTrigger = 3

	obj.physics = {}
	obj.physics.body = love.physics.newBody(World, obj.x, obj.y, "dynamic")
	obj.physics.shape = love.physics.newRectangleShape(obj.width * 0.4, obj.height * 0.75)
	obj.physics.fixture = love.physics.newFixture(obj.physics.body, obj.physics.shape)
	obj.physics.body:setMass(25)
	obj.physics.body:setFixedRotation(true)

	table.insert(ActiveEnemys, obj)
end

function Enemy.loadAssets()
	Enemy.runAnim = {}
	for i = 1, 4 do
		Enemy.runAnim[i] = love.graphics.newImage("assets/enemy/run/" .. i .. ".png")
	end
	Enemy.walkAnim = {}
	for i = 1, 4 do
		Enemy.walkAnim[i] = love.graphics.newImage("assets/enemy/walk/" .. i .. ".png")
	end

	Enemy.width = Enemy.runAnim[1]:getWidth()
	Enemy.height = Enemy.runAnim[1]:getHeight()
end

function Enemy:animate(dt)
	self.animation.timer = self.animation.timer + dt
	if self.animation.timer > self.animation.rate then
		self.animation.timer = 0
		self:setNewFrame()
	end
end

---@diagnostic disable:undefined-field,inject-field
function Enemy:setNewFrame()
	local anim = self.animation[self.state]
	if anim.current < anim.total then
		anim.current = anim.current + 1
	else
		anim.current = 1
	end
	self.animation.draw = anim.img[anim.current]
end
---@diagnostic enable:undefined-field,inject-field

function Enemy:update(dt)
	self:syncPhysics(dt)
	self:animate(dt)
end

function Enemy:syncPhysics(dt)
	self.x, self.y = self.physics.body:getPosition()
	self.physics.body:setLinearVelocity(self.xVel * self.speedMod, 100)
end

function Enemy:flipDirection()
	self.xVel = -self.xVel
end

function Enemy:incrementRage()
	self.rageCounter = self.rageCounter + 1
	if self.rageCounter > self.rageTrigger then
		self.state = "run"
		self.speedMod = 3
		self.rageCounter = 0
	else
		self.state = "walk"
		self.speedMod = 1
	end
end

function Enemy:draw()
	local scaleX = 1
	if self.xVel < 0 then
		scaleX = -1
	end
	love.graphics.draw(
		self.animation.draw,
		self.x,
		self.y + self.offsetY,
		self.r,
		scaleX,
		1,
		self.width / 2,
		self.height / 2
	)
end

function Enemy.removeAll()
	for i, v in ipairs(ActiveEnemys) do
		v.physics.body:destroy()
	end
	ActiveEnemys = {}
end

function Enemy.beginContact(a, b, collision)
	for i, enemy in ipairs(ActiveEnemys) do
		if a == enemy.physics.fixture or b == enemy.physics.fixture then
			if a == Player.physics.fixture or b == Player.physics.fixture then
				Player:takeDamage(enemy.damage)
			end
			enemy:incrementRage()
			enemy:flipDirection()
		end
	end
end

function Enemy.updateAll(dt)
	for i, enemy in ipairs(ActiveEnemys) do
		enemy:update(dt)
	end
end

function Enemy.drawAll()
	for i, enemy in ipairs(ActiveEnemys) do
		enemy:draw()
	end
end

return Enemy
