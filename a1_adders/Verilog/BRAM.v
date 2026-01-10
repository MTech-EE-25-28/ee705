
module BRAM #(parameter ADDR_WIDTH = 4, parameter DATA_WIDTH = 64)(
    input clk,
    input we,
    input en,
    input [ADDR_WIDTH-1:0] addr,
    input [DATA_WIDTH-1:0] din,
    output reg [DATA_WIDTH-1:0] dout
);

reg [DATA_WIDTH-1:0] memory [(2**ADDR_WIDTH)-1:0];

initial begin
    memory[ 0] = 64'd7653632258061;
    memory[ 1] = 64'd2310692405260;
    memory[ 2] = 64'd77309411353;
    memory[ 3] = 64'd68719476741;
    memory[ 4] = 64'd433791696916;
    memory[ 5] = 64'd7653632258061;
    memory[ 6] = 64'd2310692405260;
    memory[ 7] = 64'd77309411353;
    memory[ 8] = 64'd68719476741;
    memory[ 9] = 64'd433791696916;
    memory[10] = 64'd7653632258061;
    memory[11] = 64'd2310692405260;
    memory[12] = 64'd77309411353;
    memory[13] = 64'd68719476741;
    memory[14] = 64'd0;
    memory[15] = 64'd0;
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
