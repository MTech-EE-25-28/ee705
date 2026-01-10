
module controller (
    input clk,
    input start_stop,
    input add_sub, // 0 for add, 1 for sub
    input [63:0] dout,   
    output reg enable,
    output reg [3:0] addr,
    output reg [31:0] a,
    output reg [31:0] b,
    output reg cin
);

always @(posedge clk) begin
    if (!start_stop) begin
        enable <= 1'b1;
        addr <= 4'd0;
        a <= 32'd0;
        b <= 32'd0;
        cin <= 1'b0;
    end else begin
        enable <= 1'b1;
        addr <= addr + 4'd1;
        a <= dout[63:32];
        if (add_sub)
            b <= ~dout[31:0]; // for subtraction, invert B
        else
            b <= dout[31:0];
        cin <= add_sub; // carry-in is 1 for subtraction, 0 for addition
    end
end

endmodule
