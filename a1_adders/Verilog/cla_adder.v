
module cla_adder #(parameter WIDTH=32) (
    input [WIDTH-1:0] A,
    input [WIDTH-1:0] B,
    input CIN,
    output [WIDTH-1:0] SUM,
    output COUT
);

// Generate and Propagate signals
wire [WIDTH-1:0] G, P;
assign G = A & B;  // Generate: Gi = Ai & Bi
assign P = A ^ B;  // Propagate: Pi = Ai ^ Bi

wire [WIDTH:0] C;
assign C[0] = CIN;

// 4-bit CLA blocks
genvar i;
generate
    for (i = 0; i < WIDTH/4; i = i + 1) begin : cla_block
        cla_4bit cla_inst (
            .G(G[i*4+3:i*4]),
            .P(P[i*4+3:i*4]),
            .CIN(C[i*4]),
            .S(SUM[i*4+3:i*4]),
            .COUT(C[i*4+4])
        );
    end
endgenerate

assign COUT = C[WIDTH];

endmodule

// 4-bit Carry Look Ahead Unit
module cla_4bit (
    input [3:0] G, P,
    input CIN,
    output [3:0] S,
    output COUT
);

wire C1, C2, C3;

// Carry Look Ahead Logic
assign C1 = G[0] | (P[0] & CIN);
assign C2 = G[1] | (P[1] & G[0]) | (P[1] & P[0] & CIN);
assign C3 = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) | (P[2] & P[1] & P[0] & CIN);
assign COUT = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0]) | (P[3] & P[2] & P[1] & P[0] & CIN);

// Sum calculation
assign S[0] = P[0] ^ CIN;
assign S[1] = P[1] ^ C1;
assign S[2] = P[2] ^ C2;
assign S[3] = P[3] ^ C3;

endmodule
