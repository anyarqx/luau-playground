Playground simples feita para minha lib

Requer: LDC + DUB, Git, Python 3.12+, CMake, Ninja e um compilador C++.
Ubuntu: `sudo apt install git cmake ninja-build g++ libgl-dev libx11-dev`
Windows: use o terminal de desenvolvedor MSVC x64.

    python3 setup.py
    dub run --compiler=ldc2

## Exemplo

```lua
function draw(dt)
    ClearBackground(0x101014)
    DrawCircle(width() / 2, height() / 2, 30, 0xff6b6b)
end
```
