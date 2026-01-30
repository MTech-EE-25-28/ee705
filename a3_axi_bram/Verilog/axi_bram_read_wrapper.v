//Copyright 1986-2021 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2021.1 (lin64) Build 3247384 Thu Jun 10 19:36:07 MDT 2021
//Date        : Fri Jan 30 10:33:18 2026
//Host        : df1e818567f1 running 64-bit Ubuntu 22.04.5 LTS
//Command     : generate_target axi_bram_read_wrapper.bd
//Design      : axi_bram_read_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module axi_bram_read_wrapper
   (AXI_ACLK,
    AXI_ARESETN,
    data_out_0);
  input AXI_ACLK;
  input AXI_ARESETN;
  output [31:0]data_out_0;

  wire AXI_ACLK;
  wire AXI_ARESETN;
  wire [31:0]data_out_0;

  axi_bram_read axi_bram_read_i
       (.AXI_ACLK(AXI_ACLK),
        .AXI_ARESETN(AXI_ARESETN),
        .data_out_0(data_out_0));
endmodule
