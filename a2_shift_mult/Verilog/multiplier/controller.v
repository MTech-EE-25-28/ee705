
module controller (
    input  clk,
    input  start_stop,
    input  [31:0] dout,
    output reg enable,
    output reg [4:0] addr,
    output reg [15:0] a,
    output reg [15:0] b
);

always @(posedge clk) begin
    if (!start_stop) begin
        enable <= 1'b1;
        addr <= 4'd0;
        a <= 16'd0;
        b <= 16'd0;
    end else begin
        enable <= 1'b1;
        addr <= addr + 4'd1;
        a <= dout[31:16];
        b <= dout[15:0];
    end
end

endmodule
