`include "adder.v"
`include "controller.v"
`include "BRAM.v"

module top (
    input clk,
    input start_stop,
    input add_sub, // 0 for add, 1 for sub
    // input [63:0] din,
    output [31:0] sum,
    output cout
);

wire en;
wire [3:0] addr;
wire [31:0] a;
wire [31:0] b;
wire cin;
wire [63:0] dout;

controller ctrl (
    .clk(clk),
    .start_stop(start_stop),
    .add_sub(add_sub),
    .dout(dout),
    .enable(en),
    .addr(addr),
    .a(a),
    .b(b),
    .cin(cin)
);

adder #(32) adder_inst (
    .A(a),
    .B(b),
    .CIN(cin),
    .SUM(sum),
    .COUT(cout)
);

BRAM mem (
    .clk(clk),
    .en(en),
    .addr(addr),
    // .din(din),
    .dout(dout)
);

endmodule
