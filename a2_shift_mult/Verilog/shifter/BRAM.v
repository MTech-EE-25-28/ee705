
module BRAM #(parameter ADDR_WIDTH = 5, parameter DATA_WIDTH = 12)(
    input clk,
    input we,
    input en,
    input [ADDR_WIDTH-1:0] addr,
    input [DATA_WIDTH-1:0] din,
    output reg [DATA_WIDTH-1:0] dout
);

reg [DATA_WIDTH-1:0] memory [(2**ADDR_WIDTH)-1:0];

initial begin
    memory[ 0] = 12'd2720; memory[ 1] = 12'd2721; memory[ 2] = 12'd2722; memory[ 3] = 12'd2723;
    memory[ 4] = 12'd3844; memory[ 5] = 12'd3845; memory[ 6] = 12'd4086; memory[ 7] = 12'd4087;
    memory[ 8] = 12'd2728; memory[ 9] = 12'd2729; memory[10] = 12'd3274; memory[11] = 12'd3275;
    memory[12] = 12'd1372; memory[13] = 12'd1373; memory[14] = 12'd4094; memory[15] = 12'd4095;
    memory[16] = 12'd0006; memory[17] = 12'd0007; memory[18] = 12'd0022; memory[19] = 12'd2055;
    memory[20] = 12'd1636; memory[21] = 12'd1637; memory[22] = 12'd2456; memory[23] = 12'd2457;
    memory[24] = 12'd0248; memory[25] = 12'd3849; memory[26] = 12'd2762; memory[27] = 12'd2763;
    memory[28] = 12'd4082; memory[29] = 12'd4083; memory[30] = 12'd2044; memory[31] = 12'd4077;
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
