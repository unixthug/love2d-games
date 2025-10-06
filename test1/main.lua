-- wall ball | Adam Jones 9/3/2025 | made with Love <3
local shader
local canvas
local controller
local saveFile
local playing = true
local flashTime = 0
local flashDuration = 0.1
local x = 0
local y = love.graphics.getHeight() / 2
local moveSpeed = 400
local maxSpeed = 3400
local ballXSpeed = 100
local ballYSpeed = 100
local hiscore
local score = 0
local timeScale = 1.0
local wallSound
local paddleSound

function love.load()
    controller = love.joystick.getJoysticks()[1]
    love.window.setTitle("WALL BALL")
    love.window.setMode(800, 600)
    love.graphics.setNewFont(25)
    wallSound = love.audio.newSource("sfx/ping.wav", "static")
    paddleSound = love.audio.newSource("sfx/pong.wav", "static")
    shader = love.graphics.newShader("shaders/negative.glsl")
    canvas = love.graphics.newCanvas()
    saveFile = love.filesystem.newFile("score.dat")
    saveFile:open("r")
    hiscore = saveFile:read()
    saveFile:close()
    hiscore = tonumber(hiscore)
end

local ballx = love.graphics.getHeight() / 2
local bally = love.graphics.getWidth() / 2
local newballx = ballx
local newbally = bally
local angle

function love.draw()
    if playing then
        love.graphics.setCanvas(canvas)
        
        love.graphics.setColor(0, 0, 0)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
        
        -- player
        love.graphics.setColor(1, 1, 1)
        love.graphics.rectangle("fill", x, y, 30, 90)

        -- ball???
        love.graphics.setColor(1, 1, 1)
        love.graphics.rectangle("fill", newballx, newbally, 30, 30)
        
        -- scores
        love.graphics.print("hi-score: " .. hiscore, 640, 10)
        love.graphics.print("score: " .. score, 640, 40)
        
        love.graphics.print("angle = " .. angle, 640, 70)

        -- speed
        love.graphics.print("speed: " .. math.abs(ballXSpeed), 0,0)
        
        love.graphics.setCanvas()
        love.graphics.setShader(shader)
        love.graphics.draw(canvas, 0, 0)
        love.graphics.setShader()
    else
        love.graphics.setBackgroundColor(0.4, 0, 0)
        love.graphics.setColor(1,1,1)
        love.graphics.print("hi-score: " .. hiscore, 300, 10)
        love.graphics.print("score: " .. score, 300, 40)
        love.graphics.print("GAME OVER", 300, 200)
        love.graphics.setColor(1,1,1)
        love.graphics.rectangle("line", 230, 260, 300, 80)
        love.graphics.print("play again", 310, 280)
    end

end

function love.update(dt)
    angle = math.atan(((bally + 15) - (y + 45))/((ballx + 15) - (x + 30)))
    -- flash screen on impact
    if flashTime > 0 then
        flashTime = flashTime - dt
        shader:send("strength", 1.0)
    else
        shader:send("strength", 0.0)
    end
    ballx, bally = newballx, newbally
    if playing then
        newballx = newballx - ballXSpeed * dt
        newbally = newbally - ballYSpeed * dt
    end
    
    -- player hit
    if playing and (bally <= y + 120) and bally >= y - 30 and (ballx >= 30 and newballx <= 30) then
        ballx = 30
        paddleSound:play()
        flashTime = flashDuration
        timeScale = timeScale + 0.05
        if math.abs(ballXSpeed) < maxSpeed then
            ballXSpeed = math.floor(ballXSpeed + 50 * timeScale)
        end
        
        ballXSpeed = -ballXSpeed
        if angle > 0 then
            ballYSpeed = -100 - (100 * math.abs(angle))
        else
            ballYSpeed = 100 + (100 * math.abs(angle))
        end
        score = score + 1
    end
    
    -- GAMEOVER
    if ballx <= 0 then
        playing = false
    end

    -- borders
    if newballx >= 770 then
        wallSound:play()
        ballXSpeed = -ballXSpeed
        newballx = 770
    end
    if newbally <= 0 then
        wallSound:play()
        ballYSpeed = -ballYSpeed
        newbally = 0
    end
    if newbally >= 570 then
        wallSound:play()
        ballYSpeed = -ballYSpeed
        newbally = 570
    end

    -- controls
    if love.keyboard.isDown("up") and y >= 0 then
        y = y - moveSpeed * dt
    end
    if controller and controller:isGamepadDown("dpup") then
        y = y - moveSpeed * dt
    end
    if love.keyboard.isDown("down") and y <= 510 then
        y = y + moveSpeed * dt
    end
    if controller and controller:isGamepadDown("dpdown") then
        y = y + moveSpeed * dt
    end
end

function reset()
    -- update score
    if score > hiscore then
        saveFile:open("w")
        saveFile:write(hiscore)
        saveFile:close()
    end
    ballXSpeed = 100
    ballYSpeed = 100
    newballx = love.graphics.getWidth() / 2
    newbally = love.graphics.getHeight() / 2
    x = 0
    y = love.graphics.getHeight() / 2
    score = 0
    timeScale = 1.0
    playing = true

    love.load()
end

function love.mousepressed(x, y, button)
    if not playing then
        if button == 1 then
            if x >= 230 and x <= 230+300 and y >= 270 and y <= 270+80 then
                reset()
            end
        end
    end
end