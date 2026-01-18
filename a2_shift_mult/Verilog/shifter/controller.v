
module controller (
    input clk,
    input  start_stop,
    input  shift_dir, // 0 for left shift, 1 for right shift
    input  [11:0] dout,
    output reg enable,
    output reg [4:0] addr,
    output reg [7:0] a,
    output reg [2:0] shamt,
    output reg direction

);

always @(posedge clk) begin
    if (!start_stop) begin
        enable <= 1'b1;
        addr <= 4'd0;
        a <= 8'd0;
        shamt <= 3'd0;
        direction <= 1'b0;
    end else begin
        enable <= 1'b1;
        addr <= addr + 4'd1;
        a <= dout[11:4];
        shamt <= dout[3:1];
        direction <= dout[0];
    end
end

endmodule
