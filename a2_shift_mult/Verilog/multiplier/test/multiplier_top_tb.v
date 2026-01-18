`timescale 1ns/1ps;
module multiplier_top_tb;

reg clk;
reg start_stop;
wire [31:0] product;

top uut (
    .clk(clk),
    .start_stop(start_stop),
    .product(product)
);

initial forever #4 clk = ~clk;

initial begin
    $dumpfile("a2_shift_mult/Verilog/dumps/multiplier_top_tb.vcd");
    $dumpvars(0, multiplier_top_tb);
    clk = 1'b0; start_stop = 1'b0;
    #16;
    start_stop = 1'b1; // start
    #400;
    start_stop = 1'b0; // stop
    #16;
    $finish;
end

initial begin
    $monitor("start_stop: %b | product: %d", start_stop, product);
end

endmodule
