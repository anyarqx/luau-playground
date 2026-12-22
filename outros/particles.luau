local p = {}

function draw(dt)
    ClearBackground(0x101014)

    if IsMouseButtonDown(MOUSE.LEFT) then
        local x, y = GetMousePosition()
        for i = 1, 4 do
            table.insert(p, {x=x, y=y, vx=GetRandomValue(-120, 120),
                             vy=GetRandomValue(-220, 20), vida=1})
        end
    end

    for i = #p, 1, -1 do
        local q = p[i]
        q.vida -= dt
        q.vy += 300 * dt
        q.x += q.vx * dt
        q.y += q.vy * dt
        if q.vida <= 0.05 then
            table.remove(p, i)
        else
            DrawCircle(q.x, q.y, 4, Fade(0xff9e64, q.vida))
        end
    end
end
