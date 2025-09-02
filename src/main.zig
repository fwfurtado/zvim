pub fn main() !void {
    var tty = try fs.cwd().openFile("/dev/tty", .{ .mode = .read_write });
    defer tty.close();

    const original = try posix.tcgetattr(tty.handle);

    const raw = try enable_raw_mode(tty, original);
    defer disable_raw_mode(tty, original);

    clear_screen();

    while (true) {
        var buf: [1]u8 = undefined;
        _ = try tty.read(&buf);

        const c = buf[0];

        if (ascii.isControl(c)) {
            var esc_buffer: [8]u8 = undefined;
            const esc_read = try tty.read(&esc_buffer);

            try posix.tcsetattr(tty.handle, .NOW, raw);

            if (esc_read == 0) {
                print("<Esc>", .{});
                continue;
            }

            const ctrl_char = esc_buffer[0..esc_read];

            if (mem.eql(u8, ctrl_char, "[A")) {
                print("<Up>", .{});
            } else if (mem.eql(u8, ctrl_char, "[B")) {
                print("<Down>", .{});
            } else if (mem.eql(u8, ctrl_char, "[C")) {
                print("<Right>", .{});
            } else if (mem.eql(u8, ctrl_char, "[D")) {
                print("<Left>", .{});
            } else if (mem.eql(u8, ctrl_char, "[1~")) {
                print("<Home>", .{});
            } else if (mem.eql(u8, ctrl_char, "[4~")) {
                print("<End>", .{});
            } else if (mem.eql(u8, ctrl_char, "[3~")) {
                print("<Delete>", .{});
            } else if (mem.eql(u8, ctrl_char, "[5~")) {
                print("<PageUp>", .{});
            } else if (mem.eql(u8, ctrl_char, "[6~")) {
                print("<PageDown>", .{});
            } else if (mem.eql(u8, ctrl_char, "[2~")) {
                print("<Insert>", .{});
            } else if (mem.eql(u8, ctrl_char, "OP")) {
                print("<F1>", .{});
            } else if (mem.eql(u8, ctrl_char, "OQ")) {
                print("<F2>", .{});
            } else if (mem.eql(u8, ctrl_char, "OR")) {
                print("<F3>", .{});
            } else if (mem.eql(u8, ctrl_char, "OS")) {
                print("<F4>", .{});
            } else if (mem.eql(u8, ctrl_char, "[15~")) {
                print("<F5>", .{});
            } else if (mem.eql(u8, ctrl_char, "[17~")) {
                print("<F6>", .{});
            } else if (mem.eql(u8, ctrl_char, "[18~")) {
                print("<F7>", .{});
            } else if (mem.eql(u8, ctrl_char, "[19~")) {
                print("<F8>", .{});
            } else if (mem.eql(u8, ctrl_char, "[20~")) {
                print("<F9>", .{});
            } else if (mem.eql(u8, ctrl_char, "[21~")) {
                print("<F10>", .{});
            } else if (mem.eql(u8, ctrl_char, "[23~")) {
                print("<F11>", .{});
            } else if (mem.eql(u8, ctrl_char, "[24~")) {
                print("<F12>", .{});
            } else if (c == '\x7f') {
                print("<Backspace>", .{});
            } else {
                print("Unknown: {x}", .{ctrl_char});
            }
        } else {
            print("{c}", .{c});
        }

        if (buf[0] == 'q') {
            break;
        }
    }
}

fn clear_screen() void {
    print("\x1b[2J", .{});
}

fn enable_raw_mode(tty: fs.File, original: termios) !termios {
    var raw = original;
    raw.lflag.ECHO = false;
    raw.lflag.ICANON = false;
    raw.lflag.ISIG = false;
    raw.lflag.IEXTEN = false;

    raw.iflag.IXON = false;
    raw.iflag.ICRNL = false;
    raw.iflag.BRKINT = false;
    raw.iflag.INPCK = false;
    raw.iflag.ISTRIP = false;

    try posix.tcsetattr(tty.handle, .FLUSH, raw);

    return raw;
}

fn disable_raw_mode(tty: fs.File, original: termios) void {
    posix.tcsetattr(tty.handle, .FLUSH, original) catch |err| {
        print("Error restoring terminal settings: {}\n", .{err});
    };
}

const std = @import("std");

/// This imports the separate module containing `root.zig`. Take a look in `build.zig` for details.
const lib = @import("zvim_lib");

const allocator = std.heap.page_allocator;

const fs = std.fs;
const os = std.os;
const mem = std.mem;
const posix = std.posix;
const termios = posix.termios;
const ascii = std.ascii;
const print = std.debug.print;
