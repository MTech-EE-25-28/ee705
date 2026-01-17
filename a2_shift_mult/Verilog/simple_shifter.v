
module simple_shifter #(parameter WIDTH=8, parameter SHAMT_WIDTH=3) (
    input  [WIDTH-1:0] a,
    input  [SHAMT_WIDTH-1:0] shamt,
    input  direction, // 0 for left shift, 1 for right shift
    output [WIDTH-1:0] y
);

assign y = (direction == 0) ? (a << shamt) : (a >> shamt);

endmodule
