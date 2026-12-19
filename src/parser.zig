const std = @import("std");
const Io = std.Io;
const linux = std.os.linux;

pub const ParsedList = struct {
    const Self = @This();
    line: []const u8,
    tokens: std.ArrayList(Token),
    allocator: std.mem.Allocator,

    /// Takes in a string and outputs an array of tokens with an allocator and the input string
    pub fn init(raw: []const u8, alloc: std.mem.Allocator) !Self {
        const input = try alloc.dupe(u8, raw);

        const tokens = try lex(input) catch .{}; //TODO: handle error
        var pos: usize = 0;
        while (true) {
        }

        return .{ .line = input, .tokens = tokens, .allocator = alloc };
    }

    /// Frees token array and input string
    pub fn deinit(self: *const Self) void {
        self.allocator.free(self.tokens);
        self.allocator.free(self.input);
    }
};

fn lex(string: []u8) !std.ArrayList(Token) {
    var tokens: std.ArrayList(Token) = .empty;
    var pos: usize = 0;

    while (pos < string.len) {
        switch () {
        }
    }

    return tokens;
}

const WordPart = union(enum) {
    literal: []const u8,
    squote: []const u8,
    dquote: []WordPart,
    variable: []const u8,
};

// TODO: pipes, logic, redirection, containment
const Op = enum { };

const Token = union(enum) {
    word: []WordPart,
    op: Op, // operations such as pipes, redirection, and logic
    newline, // end of a single command
    eof, // end of the list of commands
};

// AST stuff starts here
//

const Parser = struct {
    const Self = @This();
    tokens: std.ArrayList(Token),
    pos: usize,

    pub fn new(tokens: std.ArrayList(Token)) Self {
        return Self { .tokens = tokens };
    }

    pub fn peek(self: *const Self) *Token {
        return &self.tokens[self.pos];
    }

    pub fn advance(self: *Self) Token {
        const t = self.tokens[self.pos];
        self.pos += 1;
        return t;

    }
};

// typically called ASSIGNMENT_WORD
const Variable = struct {
};

const Operator = struct {
};

// things that don't have to do with the shell
const Word = struct {
};


pub const ListNode = union(enum) {
    word: Word,
    variable: Variable,
    operator: Operator,
};

fn nextToken(input: []const u8, pos: *usize) Token {
    while (pos.* < input.len and input[pos.*] == ' ') pos.* += 1;
    if (pos.* >= input.len) return .{ .t = .eof, .text = "" };

    switch (input[pos.*]) {
        '|' => { pos.* += 1; return .{ .t = .pipe, .text = "|" }; },
        '>' => { pos.* += 1; return .{ .t = .redir_out, .text = ">" }; },
        '<' => { pos.* += 1; return .{ .t = .redir_in, .text = "<" }; },
        '&' => { pos.* += 1; return .{ .t = .bgrd, .text = "&" }; },
        ';' => { pos.* += 1; return .{ .t = .semicolon, .text = ";" }; },
        '"' => {
            pos.* += 1;
            const start = pos.*;
            while (pos.* < input.len and input[pos.*] != '"') pos.* += 1;
            const text = input[start..pos.*];
            if (pos.* < input.len) pos.* += 1;
            return .{ .t = .literal, .text = text };
        },
        else => {
            const start = pos.*;
            while (pos.* < input.len and input[pos.*] != ' ') pos.* += 1;
            return .{ .t = .word, .text = input[start..pos.*] };
        },
    }
}
