module api;

import std.algorithm : any, startsWith;
import std.conv : to;
import std.functional : toDelegate;
import std.meta : AliasSeq, staticMap;
import std.traits;

import meykolau;
import raylib;
static import rl = raylib;

int screenWidth, screenHeight;
bool screenActive;

enum Script;

@Script double width() { return screenWidth; }
@Script double height() { return screenHeight; }
@Script double rgb(double r, double g, double b) {
    return (cast(uint) r & 255) << 16 | (cast(uint) g & 255) << 8 | (cast(uint) b & 255);
}

// ---------------------------------------------------------------------------
// Automatizar turo
// ---------------------------------------------------------------------------

private immutable allowed = [
    "ClearBackground", "Draw", "IsKey", "IsMouse", "GetMouse", "GetKey", "GetChar",
    "GetTime", "GetFrameTime", "GetRandomValue", "CheckCollision", "MeasureText",
    "Fade", "ColorFromHSV", "ColorLerp", "ColorAlpha",
];

private template Wire(T) {
    alias U = Unqual!T;
    static if (is(U == Vector2)) alias Wire = AliasSeq!(float, float);
    else static if (is(U == Rectangle)) alias Wire = AliasSeq!(float, float, float, float);
    else static if (is(U == Color)) alias Wire = double; // 0xRRGGBB ou 0xAARRGGBB
    else static if (is(U == const(char)*)) alias Wire = string;
    else static if (is(U == bool)) alias Wire = bool;
    
    else static if (is(U == int) || is(U == float) || is(U == double)) alias Wire = double;
    else alias Wire = void;
}

private Color toColor(double value) {
    const v = cast(uint) cast(long) value;
    const a = v >> 24;
    return Color((v >> 16) & 255, (v >> 8) & 255, v & 255, a ? cast(ubyte) a : 255);
}

private template supported(alias fn) {
    alias R = ReturnType!fn;
    template ok(T) { enum ok = !is(Wire!T == AliasSeq!(void)) && !is(Wire!T == void); }
    static if (variadicFunctionStyle!fn != Variadic.no) enum supported = false;
    else {
        enum supported = () {
            static foreach (P; Parameters!fn) static if (!ok!P) return false;
            static if (is(R == void)) return true;
            else return ok!R;
        }();
    }
}

private template bridge(alias fn, string name) {
    alias P = staticMap!(Unqual, Parameters!fn);
    alias In = staticMap!(Wire, P);

    auto bridge(In args) {
        P native;
        static foreach (k, T; P) {{
            enum at = staticMap!(Wire, P[0 .. k]).length;
            static if (is(T == Vector2)) native[k] = Vector2(args[at], args[at + 1]);
            else static if (is(T == Rectangle))
                native[k] = Rectangle(args[at], args[at + 1], args[at + 2], args[at + 3]);
            else static if (is(T == Color)) native[k] = toColor(args[at]);
            else static if (is(T == const(char)*)) {
                import std.string : toStringz;
                native[k] = args[at].toStringz;
            }
            else native[k] = cast(T) args[at];
        }}

        alias R = Unqual!(ReturnType!fn);

        static if (name.startsWith("IsKey", "GetKey", "GetChar"))
            if (!screenActive) return R.init.toWire;

        static if (is(R == void)) fn(native);
        else return fn(native).toWire;
    }
}

private double toWire(int v) { return v; }
private double toWire(float v) { return v; }
private double toWire(double v) { return v; }
private bool toWire(bool v) { return v; }
private double toWire(Color c) { return cast(uint)(c.a ? c.a : 1) << 24 | c.r << 16 | c.g << 8 | c.b; }
private string toWire(const(char)* s) { import std.string : fromStringz; return s.fromStringz.idup; }
private auto toWire(Vector2 v) { return Returns!(float, float)(v.x, v.y); }
private auto toWire(Rectangle r) { return Returns!(float, float, float, float)(r.x, r.y, r.width, r.height); }

void expose(VM vm) {
    static foreach (name; __traits(allMembers, rl)) {
        static if (allowed.any!(p => name.startsWith(p))) {
            static if (is(typeof(__traits(getMember, rl, name)) == function)) {
                static if (supported!(__traits(getMember, rl, name)))
                    vm.registerDelegate(name, toDelegate(&bridge!(__traits(getMember, rl, name), name)));
            }
        }
    }

    static foreach (fn; getSymbolsByUDA!(api, Script))
        vm.registerDelegate(__traits(identifier, fn), toDelegate(&fn));
}

private string table(E)(string name, string prefix) {
    string result = "local " ~ name ~ "={";
    static foreach (member; __traits(allMembers, E))
        result ~= member[prefix.length .. $] ~ "=" ~ (cast(int) __traits(getMember, E, member)).to!string ~ ",";
    return result ~ "};";
}

/// Constantes KEY.* e MOUSE.*
enum prelude = table!KeyboardKey("KEY", "KEY_") ~ table!MouseButton("MOUSE", "MOUSE_BUTTON_");
