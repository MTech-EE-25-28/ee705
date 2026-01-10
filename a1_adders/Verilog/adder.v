
module adder #(parameter WIDTH = 32) (
    input [WIDTH-1:0] A,
    input [WIDTH-1:0] B,
    input CIN,
    output [WIDTH-1:0] SUM,
    output COUT
);

wire [WIDTH-1:0] B_OP = B ^ {WIDTH{CIN}}; // if strictly +, then mux is required
wire [WIDTH:0] full_sum = {1'b0, A} + {1'b0, B_OP} + { {WIDTH{1'b0}}, CIN };
assign SUM = full_sum[WIDTH-1:0];
assign COUT = full_sum[WIDTH];

endmodule
