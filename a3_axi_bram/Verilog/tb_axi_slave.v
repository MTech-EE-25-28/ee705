`timescale 1ns / 1ps
module tb_axi_slave;

reg  clock;
reg  [14:0] s_axi_araddr;
reg  s_axi_aresetn;
wire s_axi_arready;
reg  s_axi_arvalid;
reg  [14:0] s_axi_awaddr;
wire s_axi_awready;
reg  s_axi_awvalid;
reg  s_axi_bready;
wire [1:0] s_axi_bresp;
wire s_axi_bvalid;
wire [31:0] s_axi_rdata;
wire s_axi_rlast;
reg  s_axi_rready;
wire [1:0] s_axi_rresp;
wire s_axi_rvalid;
reg  [31:0] s_axi_wdata;
reg  s_axi_wlast;
wire s_axi_wready;
reg  s_axi_wvalid;

reg [31:0] read_data;

axi_bram_interface_wrapper uut (
    .clock(clock),
    .s_axi_araddr(s_axi_araddr),
    .s_axi_aresetn(s_axi_aresetn),
    .s_axi_arready(s_axi_arready),
    .s_axi_arvalid(s_axi_arvalid),
    .s_axi_awaddr(s_axi_awaddr),
    .s_axi_awready(s_axi_awready),
    .s_axi_awvalid(s_axi_awvalid),
    .s_axi_bready(s_axi_bready),
    .s_axi_bresp(s_axi_bresp),
    .s_axi_bvalid(s_axi_bvalid),
    .s_axi_rdata(s_axi_rdata),
    .s_axi_rlast(s_axi_rlast),
    .s_axi_rready(s_axi_rready),
    .s_axi_rresp(s_axi_rresp),
    .s_axi_rvalid(s_axi_rvalid),
    .s_axi_wdata(s_axi_wdata),
    .s_axi_wlast(s_axi_wlast),
    .s_axi_wready(s_axi_wready),
    .s_axi_wvalid(s_axi_wvalid)
);

// Clock generation
initial begin
    clock = 0; s_axi_aresetn = 0;
    forever #5 clock = ~clock;
end

// Task for AXI Write Transaction
task axi_write;
    input [14:0] addr;
    input [31:0] data;
    begin
        @(posedge clock);
        s_axi_awaddr <= addr;
        s_axi_awvalid <= 1;

        // Wait for address ready
        @(posedge clock);
        wait (s_axi_awready); @(posedge clock);
        s_axi_awvalid <= 0;

        // Data phase

        // Wait for write ready
        wait (s_axi_wready); @(posedge clock);
        @(posedge clock);
        s_axi_wdata <= data;
        s_axi_wvalid <= 1;
        s_axi_wlast <= 1;
        @(posedge clock);
        s_axi_wvalid <= 0;
        s_axi_wlast <= 0;

        // Response phase
        s_axi_bready <= 1;
        wait (s_axi_bvalid); @(posedge clock);
        @(posedge clock);
        s_axi_bready <= 0;

        $display("Time=%0t: Write to addr=0x%h, data=0x%h, resp=%0d",
                 $time, addr, data, s_axi_bresp);
    end
endtask

// Task for AXI Read Transaction
task axi_read;
    input [14:0] addr;
    output [31:0] data;
    begin
        @(posedge clock);
        // Address phase
        s_axi_araddr <= addr;
        s_axi_arvalid <= 1;

        // Wait for address ready
        @(posedge clock);
        wait (s_axi_arready); @(posedge clock);
        @(posedge clock);
        s_axi_arvalid <= 0;

        // Wait for data valid
        s_axi_rready <= 1;
        wait (s_axi_rvalid); @(posedge clock);
        data <= s_axi_rdata;
        @(posedge clock);
        s_axi_rready <= 0;
        $display("Time=%0t: Read from addr=0x%h, data=0x%h, resp=%0d",
                 $time, addr, data, s_axi_rresp);
    end
endtask

initial begin
    // Initialize signals
    s_axi_aresetn = 0;
    s_axi_araddr = 0;
    s_axi_arvalid = 0;
    s_axi_rready = 0;
    s_axi_awaddr = 0;
    s_axi_awvalid = 0;
    s_axi_bready = 0;
    s_axi_wdata = 0;
    s_axi_wlast = 0;
    s_axi_wvalid = 0;

    #20;
    s_axi_aresetn = 1;
    #50;

    $display("Test Case 1: Write and Read from Address 0x0000");
    axi_write(15'h0000, 32'hDADABABA);
    repeat(5) @(posedge clock);
    axi_read(15'h0000, read_data);
    repeat(5) @(posedge clock);

    $display("\nTest Case 2: Write and Read from Address 0x0004");
    axi_write(15'h0004, 32'hCAFEEFAC);
    repeat(5) @(posedge clock);
    axi_read(15'h0004, read_data);
    repeat(5) @(posedge clock);

    $display("\nTest Case 3: Write and Read from Address 0x0010");
    axi_write(15'h0010, 32'h12345678);
    repeat(5) @(posedge clock);
    axi_read(15'h0010, read_data);
    repeat(5) @(posedge clock);

    $display("\nTest Case 4: Write and Read from Address 0x0100");
    axi_write(15'h0100, 32'hAABBCCDD);
    repeat(5) @(posedge clock);
    axi_read(15'h0100, read_data);
    repeat(5) @(posedge clock);

    $display("\nTest Case 5: Sequential Writes and Reads");
    axi_write(15'h0200, 32'h11111111);
    repeat(5) @(posedge clock);
    axi_write(15'h0204, 32'h22222222);
    repeat(5) @(posedge clock);
    axi_write(15'h0208, 32'h33333333);
    repeat(5) @(posedge clock);
    axi_write(15'h020C, 32'h44444444);
    repeat(5) @(posedge clock);

    axi_read(15'h0200, read_data);
    repeat(5) @(posedge clock);
    axi_read(15'h0204, read_data);
    repeat(5) @(posedge clock);
    axi_read(15'h0208, read_data);
    repeat(5) @(posedge clock);
    axi_read(15'h020C, read_data);
    repeat(5) @(posedge clock);

    $display("\nTest Case 6: Verify Previous Data");
    axi_read(15'h0000, read_data);
    repeat(5) @(posedge clock);
    axi_read(15'h0004, read_data);
    repeat(5) @(posedge clock);
    axi_read(15'h0010, read_data);
    repeat(5) @(posedge clock);
    // #50;

    // Test Case 7: Overwrite and verify
    $display("\nTest Case 7: Overwrite and Verify");
    axi_write(15'h0000, 32'h99999999);
    repeat(5) @(posedge clock);
    axi_read(15'h0000, read_data);
    repeat(5) @(posedge clock);

    #100;
    $finish;
end

endmodule
