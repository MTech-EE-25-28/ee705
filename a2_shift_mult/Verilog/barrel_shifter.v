
module barrel_shifter #(parameter WIDTH=8, parameter SHAMT_WIDTH=3) (
    input  [WIDTH-1:0] a,
    input  [SHAMT_WIDTH-1:0] shamt,
    input  direction, // 0 for left shift, 1 for right shift
    output [WIDTH-1:0] y
);

wire [WIDTH-1:0] reversed_in, reversed_out;
wire [WIDTH-1:0] stage0_out, stage1_out, stage2_out;

// Reverse input for right shift (right shift = reverse + left shift + reverse)
genvar i;
generate
    for (i = 0; i < WIDTH; i = i + 1) begin : reverse_input
        assign reversed_in[i] = a[WIDTH-1-i];
    end
endgenerate

// Select input based on direction
wire [WIDTH-1:0] shift_input;
mux2to1 #(WIDTH) mux_input (
    .in0(a),
    .in1(reversed_in),
    .sel(direction),
    .out(shift_input)
);

// Stage 0: shift by 1
mux2to1 #(WIDTH) mux_s0 (
    .in0(shift_input),
    .in1({shift_input[WIDTH-2:0], 1'b0}),
    .sel(shamt[0]),
    .out(stage0_out)
);

// Stage 1: shift by 2
mux2to1 #(WIDTH) mux_s1 (
    .in0(stage0_out),
    .in1({stage0_out[WIDTH-3:0], 2'b00}),
    .sel(shamt[1]),
    .out(stage1_out)
);

// Stage 2: shift by 4
mux2to1 #(WIDTH) mux_s2 (
    .in0(stage1_out),
    .in1({stage1_out[WIDTH-5:0], 4'b0000}),
    .sel(shamt[2]),
    .out(stage2_out)
);

// Reverse output for right shift
generate
    for (i = 0; i < WIDTH; i = i + 1) begin : reverse_output
        assign reversed_out[i] = stage2_out[WIDTH-1-i];
    end
endgenerate

// Select final output based on direction
mux2to1 #(WIDTH) mux_output (
    .in0(stage2_out),
    .in1(reversed_out),
    .sel(direction),
    .out(y)
);

endmodule

module mux2to1 #(parameter WIDTH=8) (
    input  [WIDTH-1:0] in0,
    input  [WIDTH-1:0] in1,
    input  sel,
    output [WIDTH-1:0] out
);

assign out = sel ? in1 : in0;

endmodule
