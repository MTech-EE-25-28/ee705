
module top (
    input clk,
    input start_stop,
    output [7:0] y
);

wire en;
wire [4:0] addr;
wire [7:0] a;
wire [2:0] shamt;
wire direction;
wire [11:0] dout;

controller ctrl (
    .clk(clk),
    .start_stop(start_stop),
    .dout(dout),
    .enable(en),
    .addr(addr),
    .a(a),
    .shamt(shamt),
    .direction(direction)
);

simple_shifter #(8, 3) shifter_inst (
    .a(a),
    .shamt(shamt),
    .direction(direction),
    .y(y)
);

BRAM mem (
    .clk(clk),
    .en(en),
    .addr(addr),
    .dout(dout)
);

endmodule
