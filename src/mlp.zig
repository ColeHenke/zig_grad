const Value = @import("value.zig").Value;
const std = @import("std");

pub const Neuron = struct {
    var nin: u32 = 1;
    var allocator = std.heap.page_allocator;
    var bias = Value {.data = std.crypto.random.float(f32)};
    var weights: [nin]Value = initialize_weights(nin);
};

pub const Layer = struct {

};

pub const MLP = struct {

};

pub fn initialize_weights (comptime nin: u32) [nin]Value {
    var inputs: [nin]Value = undefined;
    for (0..nin) |input| {
        inputs[input] = Value {.data = std.crypto.random.float(f32)};
    }
    return inputs;
}