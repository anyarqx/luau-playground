local px, py, pontos = 100, 100, 0
local mx, my = 300, 200

function draw(dt)
    ClearBackground(0x101014)

    local v = 250 * dt
    if IsKeyDown(KEY.LEFT) then px -= v end
    if IsKeyDown(KEY.RIGHT) then px += v end
    if IsKeyDown(KEY.UP) then py -= v end
    if IsKeyDown(KEY.DOWN) then py += v end

    if CheckCollisionCircleRec(mx, my, 10, px, py, 30, 30) then
        pontos += 1
        mx = GetRandomValue(20, width() - 20)
        my = GetRandomValue(20, height() - 20)
    end

    DrawRectangle(px, py, 30, 30, 0x82aaff)
    DrawCircle(mx, my, 10, 0xffcb6b)
    DrawText("Pontos: " .. pontos, 12, 12, 20, 0xffffff)
end
