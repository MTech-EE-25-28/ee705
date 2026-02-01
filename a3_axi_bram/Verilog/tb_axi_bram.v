`timescale 1ns/1ps
module tb_axi_bram;

reg  AXI_ACLK;
reg  AXI_ARESETN;
wire [31:0] data_out_0;

axi_bram_read_wrapper uut (
    .AXI_ACLK(AXI_ACLK),
    .AXI_ARESETN(AXI_ARESETN),
    .data_out_0(data_out_0)
);

initial begin
    AXI_ACLK = 0; AXI_ARESETN = 0;
    forever #5 AXI_ACLK = ~AXI_ACLK;
end

initial begin
    AXI_ARESETN = 0;
    #20;
    AXI_ARESETN = 1;
    #2000;
    $finish;
end

endmodule