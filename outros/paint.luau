local tracos = {}
local ax, ay

function draw(dt)
    ClearBackground(0x101014)
    local x, y = GetMousePosition()

    if IsMouseButtonDown(MOUSE.LEFT) then
        if ax then 
            table.insert(tracos, {ax, ay, x, y, ColorFromHSV(GetTime() * 90 % 360, 0.7, 1)})
        end
        ax, ay = x, y
    else
        ax, ay = nil, nil
    end

    if IsKeyPressed(KEY.C) then tracos = {} end

    for _, t in tracos do
        DrawLineEx(t[1], t[2], t[3], t[4], 5, t[5])
    end
end
