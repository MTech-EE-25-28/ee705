
module BRAM #(parameter ADDR_WIDTH = 5, parameter DATA_WIDTH = 32)(
    input clk,
    input we,
    input en,
    input [ADDR_WIDTH-1:0] addr,
    input [DATA_WIDTH-1:0] din,
    output reg [DATA_WIDTH-1:0] dout
);

reg [DATA_WIDTH-1:0] memory [(2**ADDR_WIDTH)-1:0];

initial begin
    memory[ 1] = 32'sd655367;
    memory[ 2] = 32'sd983052;
    memory[ 3] = 32'sd524284;
    memory[ 4] = 32'sd6553550;
    memory[ 5] = 32'sd16711677;
    memory[ 6] = -32'sd393207;
    memory[ 7] = -32'sd1638360;
    memory[ 8] = -32'sd8388606;
    memory[ 9] = -32'sd458760;
    memory[10] = -32'sd1310735;
    memory[11] = -32'sd6553630;
    memory[12] = 32'sd1000;
    memory[13] = 32'sd327680000;
    memory[14] = -32'sd65470464;
    memory[15] = 32'sd8060929;
    memory[16] = 32'sd29884415;
    memory[17] = -32'sd51707903;
    memory[18] = -32'sd21037057;
    memory[19] = 32'sd458760;
    memory[20] = 32'sd983056;
    memory[21] = -32'sd327648;
    memory[22] = 32'sd65536500;
    memory[23] = 32'sd16711935;
    memory[24] = 32'sd2147418113;
    memory[25] = -32'sd2147483647;
    memory[26] = 32'sd2147418114;
    memory[27] = -32'sd2147483649;
end

always @(posedge clk) begin
    if (en) begin
        if (we) begin
            // write operation
            memory[addr] <= din;
            dout <= din; // assuming write-through behavior
        end else begin
            // read operation
            dout <= memory[addr];
        end
    end
end

endmodule
