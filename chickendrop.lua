--game where animals fall from top player clicks
--before hit the bottom
--game ends when animal hits bottom
--kenney.ln for free assets

-- Creates and randomizes marbles depending on num_marbles
-- Was going to make other things functions, but got lazy
function randomizeMarbles(num_marbles, screen_width, marble_width, marble_height)
  local marbles = {}

  for i = 1, num_marbles do
    local x = math.random(0, screen_width - marble_width)
    local y = 0 - math.random(marble_height, marble_height * 2)
    table.insert(marbles, {x = x, y = y})
  end

  return marbles
end

function love.load()
  marble = love.graphics.newImage("assets/images/planet00.png")
  backgroundImage = love.graphics.newImage("assets/images/bg.png")

  -- Powerup table, holds all powerup variables
  powerup = {
    image = love.graphics.newImage("assets/images/planet06.png"),
    cooldown = 15,
    timer = 0,
    active = false,
    data = {x = 0, y = 0}
  }

  fall_speed = 80
  normal_fall_speed = 80
  slow_fall_speed = 30

  slow_duration = 3
  slow_timer = 0
  is_slow = false

  -- Scaling new picture to 150x150
  local desired_width = 150
  width_scale = desired_width / marble:getWidth()
  scaled_width = marble:getWidth() * width_scale

  local desired_height = 150
  height_scale = desired_height / marble:getHeight()
  scaled_height = marble:getHeight() * height_scale

  math.randomseed(os.time())
  math.random(); math.random(); math.random()

  num_marbles = 5

  marbles = randomizeMarbles(num_marbles, love.graphics.getWidth(), scaled_width, scaled_height)

end

-------------------------------------------------
--MOUSE PRESS
--1 = left, 2 = right, 3 = middle wheel
-------------------------------------------------
function love.mousepressed(x, y, button, istouch)
  if button == 1 then
    -- Checks if powerup is clicked and slows fall speed if so
    if powerup.active then
      if x >= powerup.data.x and x <= powerup.data.x + scaled_width and
        y >= powerup.data.y and y <= powerup.data.y + scaled_height then
        powerup.active = false
        is_slow = true
      end
    end

    -- Check if marbles are clicked
    --print("left mouse clicked")
    for i, marble_data in ipairs(marbles) do
      if x >= marble_data.x and x <= marble_data.x + scaled_width and
         y >= marble_data.y and y <= marble_data.y + scaled_height then
        --print("in bounds")
        marble_data.y = math.random(scaled_height, scaled_height * 2) * -1
        marble_data.x = math.random(0, love.graphics.getWidth() - scaled_width)
      end
    end
  end

end

-------------------------------------------------
--UPDATE
-------------------------------------------------
function love.update(dt)
  -- For every marble in table 'marbles' apply movement
  for i, marble_data in ipairs(marbles) do
    marble_data.y = marble_data.y + fall_speed * dt

    -- End game if marble reaches bottom
    if marble_data.y + scaled_height >= love.graphics.getHeight() then
      --print("over the edge")
      love.event.quit()
    end
  end

  -- Timer for powerup
  if not powerup.active then
    powerup.timer = powerup.timer + dt
  end

  -- Spawns in power up when timer is up
  if not powerup.active and powerup.timer >= powerup.cooldown then
    powerup.data.x = math.random(0, love.graphics.getWidth() - scaled_width)
    powerup.data.y = -math.random(scaled_height, scaled_height * 2)
    powerup.active = true
    powerup.timer = 0
  end

  -- Apply movement to powerup
  if powerup.active then
    powerup.data.y = powerup.data.y + fall_speed * dt
    if powerup.data.y + scaled_height >= love.graphics.getHeight() then
      powerup.active = false
    end
  end

  -- Timer for slow effect
  if is_slow then
    fall_speed = slow_fall_speed
    slow_timer = slow_timer + dt
    if slow_timer > slow_duration then
      is_slow = false
      slow_timer = 0
    end
  else
    fall_speed = normal_fall_speed
  end
end

-------------------------------------------------
--DRAW
-------------------------------------------------
function love.draw()
  local window_width = love.graphics.getWidth()
  local window_height = love.graphics.getHeight()

  local bg_width = backgroundImage:getWidth()
  local bg_height = backgroundImage:getHeight()

  local scale_x = window_width / bg_width
  local scale_y = window_height / bg_height

  -- Scaling background to window size
  love.graphics.draw(backgroundImage, 0, 0, 0, scale_x, scale_y)

  if powerup.active then
    love.graphics.draw(powerup.image, powerup.data.x, powerup.data.y, 0, width_scale, height_scale)
  end

  for i, marble_data in ipairs(marbles) do
    love.graphics.draw(marble, marble_data.x, marble_data.y, 0, width_scale, height_scale)
  end

end
