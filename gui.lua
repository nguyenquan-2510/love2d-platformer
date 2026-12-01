local Player = require("player")

local GUI = {}

function GUI:load()
	self.coins = {}
	self.coins.img = love.graphics.newImage("assets/coin.png")
	self.coins.width = self.coins.img:getWidth()
	self.coins.height = self.coins.img:getHeight()
	self.coins.scale = 3
	self.coins.x = love.graphics.getWidth() - 200
	self.coins.y = 50

	self.font = love.graphics.newFont("assets/bit.ttf", 36)

	self.hearts = {}
	self.hearts.img = love.graphics.newImage("assets/heart.png")
	self.hearts.width = self.hearts.img:getWidth()
	self.hearts.height = self.hearts.img:getHeight()
	self.hearts.x = 0
	self.hearts.y = 30
	self.hearts.scale = 3
	self.hearts.spacing = self.hearts.width * self.hearts.scale + 30
end

function GUI:update(dt) end

function GUI:draw()
	self:displayCoins()
	self:displayHearts()
end

function GUI:displayHearts()
	for i = 1, Player.health.current do
		local x = self.hearts.x + self.hearts.spacing * i
		love.graphics.draw(self.hearts.img, x, self.hearts.y, 0, self.hearts.scale, self.hearts.scale)
	end
end

function GUI:displayCoins()
	love.graphics.draw(
		self.coins.img,
		self.coins.x,
		self.coins.y,
		0,
		self.coins.scale,
		self.coins.scale,
		self.coins.width / 2,
		self.coins.height / 2
	)
	love.graphics.setFont(self.font)
	love.graphics.setColor(0, 0, 0, 0.5)
	love.graphics.print(
		": " .. Player.coins,
		self.coins.x + self.coins.width * self.coins.scale + 2,
		self.coins.y + self.coins.height / 2 * self.coins.scale - self.font:getHeight() / 2 + 2
	)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.print(
		": " .. Player.coins,
		self.coins.x + self.coins.width * self.coins.scale,
		self.coins.y + self.coins.height / 2 * self.coins.scale - self.font:getHeight() / 2
	)
end
return GUI
