const std = @import("std");

const print = std.debug.print;

const Value = @import("value.zig").Value;

pub fn main() !void {
    var v1 = Value {
        .data = 1
    };

    var v2 = Value {
        .data = 2
    };

    var v3 = v1.add(&v2) catch Value{.data = 1};

    var v4 = Value {
        .data = 4
    };

    var v5 = v3.mul(&v4) catch Value{.data = 1};

    v5.backward();

    v1.to_string();
    v2.to_string();
    v3.to_string();
    v4.to_string();
    v5.to_string();
}
