const Value = @import("value.zig").Value;
const std = @import("std");

pub const Neuron = struct {
    const nin: u32 = 1;
    var bias = Value {.data = std.crypto.random.float(f32)};
    var weights: [nin]Value = initialize_weights();

    pub fn parameters(self: *Neuron) [self.*.nin + 1]Value {
        return weights ++ @as([1]Value, bias);
    }

    fn initialize_weights(self: *Neuron) [self.*.nin]Value {
        var inputs: [self.*.nin]Value = undefined;
        for (0..self.*.nin) |input| {
            inputs[input] = Value {.data = std.crypto.random.float(f32)};
        }
        return inputs;
    }
};

pub const Layer = struct {
    const nin: u32 = 1;
    const nout: u32 = 1;
    var neurons: [nout]Neuron = initialize_neurons(nout);

    pub fn parameters (self: *Layer) [self.*.nin * self.*.nout]Value {
        var weights: [self.*.nin * self.*.nout]Value = undefined;
        var i = 0;

        for (neurons) |neuron| {
            for (neuron.parameters()) |param| {
                weights[i] = param;
                i += 1;
            }
        }
    }

    fn initialize_neurons(self: *Layer) [self.*.nout]Neuron {
        var inputs: [self.*.nout]Neuron = undefined;
        for (0..self.*.nout) |neuron| {
            inputs[neuron] = Neuron{self.*.nin};
        }
        return inputs;
    }
};

pub const MLP = struct {

};