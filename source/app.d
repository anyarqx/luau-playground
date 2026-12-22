import std.algorithm : startsWith;
import std.file : exists, readText, write;

import fluid;
import fluid.theme;
import meykolau;
import raylib;

import api;
import highlight;

enum scriptFile = "main.luau";
enum ready = "F5 reinicia";

enum example = `
local x, y, vx, vy = 100, 100, 180, 140

function draw(dt)
    ClearBackground(0x101014)

    x += vx * dt
    y += vy * dt
    if x < 20 or x > width() - 20 then vx = -vx end
    if y < 20 or y > height() - 20 then vy = -vy end

    DrawCircle(x, y, 20, 0xff6b6b)

    local mx, my = GetMousePosition()
    if IsMouseButtonDown(MOUSE.LEFT) then
        DrawCircleLines(mx, my, 40, 0xffffff)
    end

    DrawText("clique aqui", 12, 12, 20, 0x888888)
end
`;

class Screen : Node {
    Rectangle area;
    override void resizeImpl(Vector2) { minSize = Vector2(0, 0); }
    override void drawImpl(Rectangle, Rectangle inner) { area = inner; }
}

struct Session {
    VM vm;
    Function frame;
    bool failed;

    void close() {
        if (vm is null) return;
        frame.release();
        vm.close();
        vm = null;
    }
}

Session compileScript(string code) {
    VMOptions options;
    options.limits.deadlineMillis = 250;
    options.logSink = (string message) { import std.stdio; writeln(message); stdout.flush(); };

    auto vm = new VM(options);
    scope (failure) vm.close();
    expose(vm);
    auto frame = vm.execute!Function(prelude ~ code ~ "\nreturn draw", scriptFile);
    return Session(vm, frame);
}

Theme makeTheme() {
    auto mono = Style.loadTypeface("mono.ttf");
    return fluidDefaultTheme.derive(
        rule!Frame(backgroundColor = color("#16161c")),
        rule!ScrollInput(backgroundColor = color("#16161c")),
        rule!ScrollInputHandle(backgroundColor = color("#33333f")),
        rule!Label(textColor = color("#77778a"), typeface = mono, fontSize = 12.pt),
        rule!CodeInput(
            typeface = mono,
            fontSize = 12.pt,
            backgroundColor = color("#16161c"),
            textColor = color("#d8d8e0"),
            border = 0,
            when!`a.token == "keyword"`(textColor = color("#c792ea")),
            when!`a.token == "text"`(textColor = color("#c3e88d")),
            when!`a.token == "number"`(textColor = color("#f78c6c")),
            when!`a.token == "comment"`(textColor = color("#676e95")),
            when!`a.token == "call"`(textColor = color("#82aaff")),
        ),
    );
}

void main() {
    SetConfigFlags(ConfigFlags.FLAG_WINDOW_RESIZABLE | ConfigFlags.FLAG_VSYNC_HINT);
    SetTraceLogLevel(TraceLogLevel.LOG_WARNING);
    InitWindow(1100, 650, "Luau playground");
    SetExitKey(0); // Talvez enviar pro scripting?
    SetTargetFPS(60);
    scope (exit) CloseWindow();

    auto source = scriptFile.exists ? scriptFile.readText : example;

    auto editor = codeInput(.layout!(1, "fill"), new LuauHighlighter);
    editor.value = source;
    auto screen = new Screen;
    screen.layout = .layout!(1, "fill");

    auto status = label(ready);

    auto root = vframe(
        makeTheme(),
        .layout!(1, "fill"),
        hframe(
            .layout!(1, "fill"),
            vscrollFrame(.layout!(1, "fill"), editor),
            screen,
        ),
        status,
    );

    Session session;
    scope (exit) session.close();

    void report(string message) {
        status.text = message;
        status.updateSize();
    }

    void reload() {
        try {
            auto next = compileScript(source);
            session.close();
            session = next;
            report(ready);
        }
        catch (Exception e)
            report(e.msg.startsWith(":") ? scriptFile ~ e.msg : e.msg);
    }

    reload();
    double editedAt = 0;
    bool dirty, focused;

    while (!WindowShouldClose) {
        BeginDrawing();
        ClearBackground(Color(22, 22, 28, 255));
        root.draw();
        if (!focused) {
            editor.focus();
            focused = true;
        }

        // Recarrega 0,3 s após a última tecla (F5 reinicia instantaneamente)
        const current = editor.value.toString;
        if (current != source) {
            source = current.idup;
            editedAt = GetTime();
            dirty = true;
        }
        if (IsKeyPressed(KeyboardKey.KEY_F5) || (dirty && GetTime() - editedAt > 0.3)) {
            dirty = false;
            scriptFile.write(source);
            reload();
        }

        run(session, screen.area, &report);
        EndDrawing();
    }
}

void run(ref Session session, Rectangle area, scope void delegate(string) report) {
    version (OSX) const scale = Vector2(1, 1);
    else const dpi = GetWindowScaleDPI(), global = getGlobalScale(),
        scale = Vector2(dpi.x * global.x, dpi.y * global.y);

    const x = area.x * scale.x, y = area.y * scale.y;
    const w = area.width * scale.x, h = area.height * scale.y;

    screenWidth = cast(int) area.width;
    screenHeight = cast(int) area.height;
    screenActive = CheckCollisionPointRec(GetMousePosition(), Rectangle(x, y, w, h));

    BeginScissorMode(cast(int) x, cast(int) y, cast(int) w, cast(int) h);
    DrawRectangleRec(Rectangle(x, y, w, h), Color(0, 0, 0, 255));

    if (session.vm !is null && !session.failed) {
        SetMouseOffset(cast(int) -x, cast(int) -y);
        SetMouseScale(1 / scale.x, 1 / scale.y);
        BeginMode2D(Camera2D(Vector2(x, y), Vector2(0, 0), 0, scale.x));
        scope (exit) {
            EndMode2D();
            SetMouseOffset(0, 0);
            SetMouseScale(1, 1);
        }

        try session.frame.call!void(GetFrameTime());
        catch (Exception e) {
            session.failed = true;
            report(e.msg);
        }
    }
    EndScissorMode();
}
