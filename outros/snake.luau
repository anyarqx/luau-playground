local T, N = 20, 18
local cobra, dx, dy, px, py, comida, tempo, morto

local function reiniciar()
    cobra = {{x=5, y=9}}
    dx, dy, px, py = 1, 0, 1, 0
    comida, tempo, morto = {x=12, y=9}, 0, false
end
reiniciar()

local function passo()
    dx, dy = px, py
    local c = {x=(cobra[1].x + dx) % N, y=(cobra[1].y + dy) % N}
    for _, p in cobra do
        if p.x == c.x and p.y == c.y then morto = true; return end
    end
    table.insert(cobra, 1, c)
    if c.x == comida.x and c.y == comida.y then
        comida = {x=GetRandomValue(0, N - 1), y=GetRandomValue(0, N - 1)}
    else
        table.remove(cobra)
    end
end

function draw(dt)
    ClearBackground(0x101014)
    if IsKeyPressed(KEY.LEFT) and dx == 0 then px, py = -1, 0 end
    if IsKeyPressed(KEY.RIGHT) and dx == 0 then px, py = 1, 0 end
    if IsKeyPressed(KEY.UP) and dy == 0 then px, py = 0, -1 end
    if IsKeyPressed(KEY.DOWN) and dy == 0 then px, py = 0, 1 end
    if morto and IsKeyPressed(KEY.ENTER) then reiniciar() end

    tempo += dt
    if tempo > 0.12 and not morto then tempo = 0; passo() end

    DrawRectangleLines(0, 0, T * N, T * N, 0x333344)
    for _, p in cobra do
        DrawRectangle(p.x * T + 1, p.y * T + 1, T - 2, T - 2, 0xc3e88d)
    end
    DrawRectangle(comida.x * T + 1, comida.y * T + 1, T - 2, T - 2, 0xff6b6b)
    if morto then DrawText("MORREU", 110, 170, 20, 0xffffff) end
end
