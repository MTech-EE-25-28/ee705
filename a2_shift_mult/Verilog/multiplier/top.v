
module top (
    input clk,
    input start_stop,
    output [31:0] product
);

wire en;
wire [4:0] addr;
wire [15:0] a;
wire [15:0] b;
wire [31:0] dout;

controller ctrl (
    .clk(clk),
    .start_stop(start_stop),
    .dout(dout),
    .enable(en),
    .addr(addr),
    .a(a),
    .b(b)
);

// simple_multiplier #(16) mult_inst (
//     .a(a),
//     .b(b),
//     .product(product)
// );

dadda_multiplier #(16) dadda_inst (
    .a(a),
    .b(b),
    .product(product)
);

BRAM mem (
    .clk(clk),
    .en(en),
    .addr(addr),
    .dout(dout)
);

endmodule
