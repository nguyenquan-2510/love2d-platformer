local Camera = {}

Camera.x = 0
Camera.y = 0
Camera.scale = 2

function Camera:apply()
	love.graphics.push()
	love.graphics.scale(self.scale, self.scale)
	love.graphics.translate(-self.x, -self.y)
end

function Camera:clear()
	love.graphics.pop()
end

function Camera:setPosition(x, y)
	self.x = x - love.graphics.getWidth() / 2 / self.scale
	self.y = y

	local rx = self.x + love.graphics.getWidth() / 2

	if self.x < 0 then
		self.x = 0
	elseif rx > MapWidth then
		self.x = MapWidth - love.graphics.getWidth() / 2
	end
end

return Camera
