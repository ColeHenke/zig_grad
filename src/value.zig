const std = @import("std");
const math = std.math;


pub const Value = struct {

    var allocator = std.heap.page_allocator;
    pub var count: u8 = 0;

    data: f32,
    grad: f32 = 0.0,
    _op: u8 = ' ',
    _inputs: []const *Value = &.{},
    _backward: ?*const fn(*Value) void = null,

    pub fn add(self: *Value, other: *Value) !Value {
        const inputs = try allocator.alloc(*Value, 2);
        inputs[0] = self;
        inputs[1] = other;

        const out = Value{
            .data = self.data + other.data,
            ._op = '+',
            ._inputs = inputs,
            ._backward = addBackward
        };

        return out;
    }

    fn addBackward(self: *Value) void {
        self._inputs[0].grad += self.grad;
        self._inputs[1].grad += self.grad;
    }

    pub fn mul(self: *Value, other: *Value) !Value {
        const inputs = try allocator.alloc(*Value, 2);
        inputs[0] = self;
        inputs[1] = other;

        const out = Value{
            .data = self.data * other.data,
            ._op = '*',
            ._inputs = inputs,
            ._backward = mulBackward
        };

        return out;
    }

    fn mulBackward(self: *Value) void {
        self._inputs[0].grad += self._inputs[1].data * self.grad;
        self._inputs[1].grad += self._inputs[0].data * self.grad;
    }

    pub fn tanh(self: *Value) Value {
        const inputs = try allocator.alloc(*Value, 1);
        inputs[0] = self;

        const out = Value{
            .data = (math.exp(2 * self.data) - 1) / (math.exp(2 * self.data) + 1),
            ._inputs = inputs,
            ._op = 't',
            ._backward = tanhBackward
        };

        return out;
    }

    fn tanhBackward(self: *Value) void {
        self.grad = 1 - (self.tanh() * self.tanh());
    }

    pub fn backward(self: *Value) void {
        var topo: std.ArrayList(*Value) = .empty;
        var visited_nodes = std.AutoHashMap(*Value, u8).init(allocator);

        const build_topo = struct{
            fn build_topo(v: *Value,
                _visited_nodes: *std.AutoHashMap(*Value, u8),
                topological_ordering: *std.ArrayList(*Value)) void {
                if (!_visited_nodes.*.contains(v)) {
                    _visited_nodes.put(v, ' ') catch return;

                    for (v._inputs) |child| {
                        build_topo(child, _visited_nodes, topological_ordering);
                    }
                    topological_ordering.append(allocator, v) catch return;
                }
            }
        };
        build_topo.build_topo(self, &visited_nodes, &topo);

        self.grad = 1;

        for (0..topo.items.len) |i| {
            const node = topo.items[topo.items.len - 1 - i];
            if (node._backward) | f| {
                f(node);
            }
        }
    }

    pub fn to_string(self: Value) void {
        std.debug.print("Value(data={}, grad={}, op={c})\n",
            .{self.data, self.grad, self._op,});
    }
};