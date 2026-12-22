local jy, cy = 200, 200
local bx, by, vx, vy = 200, 200, 260, 180
local eu, pc = 0, 0

function draw(dt)
    ClearBackground(0x101014)
    local w, h = width(), height()

    if IsKeyDown(KEY.W) then jy -= 300 * dt end
    if IsKeyDown(KEY.S) then jy += 300 * dt end
    cy += math.clamp(by - (cy + 40), -180 * dt, 180 * dt)

    bx += vx * dt
    by += vy * dt
    if by < 8 then vy = math.abs(vy) elseif by > h - 8 then vy = -math.abs(vy) end

    if CheckCollisionCircleRec(bx, by, 8, 20, jy, 10, 80) then vx = math.abs(vx) end
    if CheckCollisionCircleRec(bx, by, 8, w - 30, cy, 10, 80) then vx = -math.abs(vx) end

    if bx < 0 then pc += 1; bx, by = w / 2, h / 2 end
    if bx > w then eu += 1; bx, by = w / 2, h / 2 end

    DrawRectangle(20, jy, 10, 80, 0xffffff)
    DrawRectangle(w - 30, cy, 10, 80, 0xffffff)
    DrawCircle(bx, by, 8, 0xffcb6b)
    DrawText(eu .. "  x  " .. pc, w / 2 - 30, 12, 24, 0x888888)
end
