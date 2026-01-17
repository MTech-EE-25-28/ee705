
module simple_multiplier #(parameter WIDTH=16) (
    input  signed [WIDTH-1:0] a,
    input  signed [WIDTH-1:0] b,
    output signed [2*WIDTH-1:0] product
);

assign product = a * b;

endmodule
