local Player = {}

function Player:load()
	self.x = 100
	self.y = 0
	self.width = 20
	self.height = 60

	self.startX = self.x
	self.startY = self.y

	self.xVel = 0
	self.yVel = 0
	self.maxSpeed = 200
	self.acceleration = 4000
	self.friction = 3500
	self.gravity = 1500

	self.alive = true

	self.grounded = false

	self.jumpAmount = -500
	self.hasDoubleJump = true

	self.graceTime = 0
	self.graceDuration = 0.1

	self.direction = "right"
	self.state = "idle"

	self:loadAssets()

	self.physics = {}
	self.physics.body = love.physics.newBody(World, self.x, self.y, "dynamic")
	self.physics.body:setFixedRotation(true)
	self.physics.shape = love.physics.newRectangleShape(self.width, self.height)
	self.physics.fixture = love.physics.newFixture(self.physics.body, self.physics.shape)
	self.physics.body:setGravityScale(0)

	self.coins = 0
	self.health = { current = 3, max = 3 }

	self.color = {
		red = 1,
		green = 1,
		blue = 1,
		speed = 3,
	}
end

function Player:respawn()
	if not self.alive then
		self:resetPosition()
		self.health.current = self.health.max
		self.alive = true
	end
end

function Player:takeDamage(amount)
	self:tintRed()
	if self.health.current - amount > 0 then
		self.health.current = self.health.current - amount
	else
		self.health.current = 0
		self:die()
	end
	print("Player health: " .. self.health.current)
end

function Player:die()
	print("U died ok? Skill issue !")
	self.alive = false
end

function Player:inscreaseCoin()
	self.coins = self.coins + 1
end

function Player:update(dt)
	self:untint(dt)
	self:respawn()
	self:setState()
	self:setDirection()
	self:animate(dt)
	self:decreaseGraceTime(dt)
	self:syncPhysics()
	self:move(dt)
	self:applyGravity(dt)
end

function Player:setState()
	if not self.grounded then
		self.state = "air"
	elseif self.xVel == 0 then
		self.state = "idle"
	else
		self.state = "run"
	end
end

function Player:setDirection()
	if self.xVel < 0 then
		self.direction = "left"
	elseif self.xVel > 0 then
		self.direction = "right"
	end
end

function Player:animate(dt)
	self.animation.timer = self.animation.timer + dt
	if self.animation.timer > self.animation.rate then
		self.animation.timer = 0
		self:setNewFrame()
	end
end

---@diagnostic disable:undefined-field,inject-field
function Player:setNewFrame()
	local anim = self.animation[self.state]
	if anim.current < anim.total then
		anim.current = anim.current + 1
	else
		anim.current = 1
	end
	self.animation.draw = anim.img[anim.current]
end
---@diagnostic enable:undefined-field,inject-field

function Player:loadAssets()
	self.animation = { timer = 0, rate = 0.1 }

	self.animation.run = { total = 6, current = 1 }
	self.animation.run.img = {}
	for i = 1, self.animation.run.total do
		self.animation.run.img[i] = love.graphics.newImage("assets/player/run/" .. tostring(i) .. ".png")
	end

	self.animation.idle = { total = 4, current = 1 }
	self.animation.idle.img = {}
	for i = 1, self.animation.idle.total do
		self.animation.idle.img[i] = love.graphics.newImage("assets/player/idle/" .. tostring(i) .. ".png")
	end

	self.animation.air = { total = 4, current = 1 }
	self.animation.air.img = {}
	for i = 1, self.animation.air.total do
		self.animation.air.img[i] = love.graphics.newImage("assets/player/air/" .. tostring(i) .. ".png")
	end

	self.animation.draw = self.animation.idle.img[1]
	self.animation.width = self.animation.draw:getWidth()

	self.animation.height = self.animation.draw:getHeight()
end
function Player:syncPhysics()
	self.x, self.y = self.physics.body:getPosition()
	self.physics.body:setLinearVelocity(self.xVel, self.yVel)
end

function Player:move(dt)
	if love.keyboard.isDown("right", "d") then
		self.xVel = math.min(self.xVel + self.acceleration * dt, self.maxSpeed)
	elseif love.keyboard.isDown("left", "a") then
		self.xVel = math.max(self.xVel - self.acceleration * dt, -self.maxSpeed)
	else
		self:applyFriction(dt)
	end
end

function Player:applyGravity(dt)
	if not self.grounded then
		self.yVel = self.yVel + self.gravity * dt
	end
end

function Player:applyFriction(dt)
	if self.xVel > 0 then
		-- if self.xVel - self.friction * dt > 0 then
		-- 	self.xVel = self.xVel - self.friction * dt
		-- else
		-- 	self.xVel = 0
		-- end
		self.xVel = math.max(0, self.xVel - self.friction * dt)
	elseif self.xVel < 0 then
		-- if self.xVel + self.friction * dt < 0 then
		-- 	self.xVel = self.xVel + self.friction * dt
		-- else
		-- 	self.xVel = 0
		-- end
		self.xVel = math.min(0, self.xVel + self.friction * dt)
	end
end

function Player:resetPosition()
	self.physics.body:setPosition(self.startX, self.startY)
end

function Player:beginContact(a, b, collision)
	if self.grounded then
		return
	end
	local nx, ny = collision:getNormal()
	if a == self.physics.fixture then
		if ny > 0 then
			self:land(collision)
		elseif ny < 0 then
			self.yVel = 0
		end
	elseif b == self.physics.fixture then
		if ny < 0 then
			self:land(collision)
		elseif ny > 0 then
			self.yVel = 0
		end
	end
end

function Player:land(collision)
	self.currentGroundCollision = collision
	self.yVel = 0
	self.grounded = true
	self.hasDoubleJump = true
	self.graceTime = self.graceDuration
end

function Player:endContact(a, b, collision)
	if a == Player.physics.fixture or b == Player.physics.fixture then
		if self.currentGroundCollision == collision then
			self.grounded = false
		end
	end
end

function Player:decreaseGraceTime(dt)
	if not self.grounded then
		self.graceTime = self.graceTime - dt
	end
end

function Player:jump(key)
	if key == "up" or key == "w" then
		if self.grounded or self.graceTime > 0 then
			self.yVel = self.jumpAmount
			self.graceTime = 0
		elseif self.hasDoubleJump then
			self.hasDoubleJump = false
			self.yVel = self.jumpAmount * 0.8
		end
	end
end

function Player:tintRed()
	self.color.blue = 0
	self.color.green = 0
end

function Player:untint(dt)
	self.color.red = math.min(self.color.red + self.color.speed * dt, 1)
	self.color.green = math.min(self.color.green + self.color.speed * dt, 1)
	self.color.blue = math.min(self.color.blue + self.color.speed * dt, 1)
end

function Player:draw()
	local scaleX = 1
	love.graphics.rectangle("fill", self.x - self.width / 2, self.y - self.height / 2, self.width, self.height)
	if self.direction == "left" then
		scaleX = -1
	end
	love.graphics.setColor(self.color.red, self.color.green, self.color.blue)
	love.graphics.draw(
		self.animation.draw,
		self.x,
		self.y,
		0,
		scaleX,
		1,
		self.animation.width / 2,
		self.animation.height / 2
	)
	love.graphics.setColor(1, 1, 1, 1)
end

return Player
