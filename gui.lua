GUI = {}

function GUI:load()
	self.coins = {}
	self.coins.img = love.graphics.newImage("assets/coin.png")
	self.coins.width = self.coins.img:getWidth()
	self.coins.height = self.coins.img:getHeight()
	self.coins.scale = 3
	self.coins.x = 50
	self.coins.y = 50
	self.font = love.graphics.newFont("assets/bit.ttf", 36)
end

function GUI:update(dt) end

function GUI:draw()
	self:displayCoins()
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
