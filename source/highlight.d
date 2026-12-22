module highlight;

import std.ascii : isAlpha, isAlphaNum, isDigit, isWhite;
import std.algorithm : canFind, min;
import std.conv : to;
import std.range : assumeSorted;
import std.string : indexOf;

import fluid;
import fluid.text;

private enum Token : ubyte { none, keyword, text, number, comment, call }

private immutable keywords = [
    "and", "break", "continue", "do", "else", "elseif", "end", "export", "false", "for",
    "function", "if", "in", "local", "nil", "not", "or", "repeat", "return", "then",
    "true", "type", "until", "while",
];

class LuauHighlighter : CodeHighlighter {

    private CodeSlice[] slices;

    const(char)[] nextTokenName(CodeToken index) @safe {
        return index <= Token.max ? (cast(Token) index).to!string : null;
    }

    // Basico suficiente pra um Playground
    void parse(Rope rope, TextInterval, TextInterval, TextInterval) @safe {
        const src = rope.to!string;
        slices = null;

        size_t i;
        void add(size_t start, Token token) { slices ~= CodeSlice(start, i, token); }

        static bool isWord(char c) { return isAlphaNum(c) || c == '_'; }
        char peek(size_t at) { return at < src.length ? src[at] : '\0'; }

        bool longBracket() {
            if (peek(i) != '[') return false;
            size_t j = i + 1;
            while (peek(j) == '=') j++;
            if (peek(j) != '[') return false;
            auto close = "]" ~ src[i + 1 .. j] ~ "]";
            const found = src[j + 1 .. $].indexOf(close);
            i = found < 0 ? src.length : j + 1 + found + close.length;
            return true;
        }

        while (i < src.length) {
            const start = i;
            const c = src[i];

            if (c == '-' && peek(i + 1) == '-') {
                i += 2;
                if (!longBracket())
                    while (i < src.length && src[i] != '\n') i++;
                add(start, Token.comment);
            }
            else if (c == '"' || c == '\'' || c == '`') {
                for (i++; i < src.length && src[i] != c && src[i] != '\n'; i++)
                    if (src[i] == '\\') i++;
                i = min(i + 1, src.length);
                add(start, Token.text);
            }
            else if (longBracket()) add(start, Token.text);
            else if (isDigit(c)) {
                while (isWord(peek(i)) || peek(i) == '.') i++;
                add(start, Token.number);
            }
            else if (isWord(c)) {
                while (isWord(peek(i))) i++;
                size_t next = i;
                while (peek(next) == ' ') next++;
                if (keywords.canFind(src[start .. i])) add(start, Token.keyword);
                else if (peek(next) == '(') add(start, Token.call);
            }
            else i++;
        }
    }

    CodeSlice query(size_t byteIndex) @safe {
        auto rest = slices.assumeSorted!((a, b) => a.end < b.end)
            .upperBound(CodeSlice(0, byteIndex, 0));
        return rest.empty ? CodeSlice.init : rest.front;
    }
}
