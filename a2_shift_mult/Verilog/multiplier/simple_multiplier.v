
module simple_multiplier #(parameter WIDTH=16) (
    input  [WIDTH-1:0] a,
    input  [WIDTH-1:0] b,
    output [2*WIDTH-1:0] product
);

// if both input and output uses signed numbers, simple multiplication can be used
wire [WIDTH-1:0] a_norm = a[WIDTH-1] ? (~a + 1) : a;
wire [WIDTH-1:0] b_norm = b[WIDTH-1] ? (~b + 1) : b;
wire [2*WIDTH-1:0] result = a_norm * b_norm;
wire sign = a[WIDTH-1] ^ b[WIDTH-1];

assign product = sign ? (~result + 1) : result;

endmodule
