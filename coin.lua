local Player = require("player")

local Coin = {}
Coin.__index = Coin

local ActiveCoins = {}

function Coin.new(x, y)
	local obj = setmetatable({}, Coin)
	obj.x = x
	obj.y = y
	obj.img = love.graphics.newImage("assets/coin.png")
	obj.width = obj.img:getWidth()
	obj.height = obj.img:getHeight()
	obj.scaleX = 1
	obj.randomTimeOffset = math.random(0, 100)

	obj.physics = {}
	obj.physics.body = love.physics.newBody(World, obj.x, obj.y, "static")
	obj.physics.shape = love.physics.newRectangleShape(obj.width, obj.height)
	obj.physics.fixture = love.physics.newFixture(obj.physics.body, obj.physics.shape)
	obj.physics.fixture:setSensor(true)

	obj.toBeRemoved = false

	table.insert(ActiveCoins, obj)
end

function Coin.beginContact(a, b, collision)
	for i, coin in ipairs(ActiveCoins) do
		if a == coin.physics.fixture or b == coin.physics.fixture then
			if a == Player.physics.fixture or b == Player.physics.fixture then
				coin.toBeRemoved = true
				return true
			end
		end
	end
end

function Coin:endContact(a, b, collision) end

function Coin:checkRemove()
	if self.toBeRemoved then
		self:remove()
	end
end

function Coin:remove()
	for i, coin in ipairs(ActiveCoins) do
		if coin == self then
			self.physics.body:destroy()
			Player:inscreaseCoin()
			print(Player.coins)
			table.remove(ActiveCoins, i)
		end
	end
end

function Coin.removeAll()
	for i, v in ipairs(ActiveCoins) do
		v.physics.body:destroy()
	end
	ActiveCoins = {}
end

function Coin:update(dt)
	self:checkRemove()
	self:spin(dt)
end

function Coin:spin(dt)
	self.scaleX = math.sin(love.timer.getTime() * 2 + self.randomTimeOffset)
end

function Coin:draw()
	love.graphics.draw(self.img, self.x, self.y, 0, self.scaleX, 1, self.width / 2, self.height / 2)
end

function Coin.updateAll(dt)
	for i, coin in ipairs(ActiveCoins) do
		coin:update(dt)
	end
end

function Coin.drawAll()
	for i, coin in ipairs(ActiveCoins) do
		coin:draw()
	end
end
return Coin
