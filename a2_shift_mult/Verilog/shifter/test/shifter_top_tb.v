`timescale 1ns/1ps;
module shifter_top_tb;

reg clk;
reg start_stop;
wire [7:0] y;

top uut (
    .clk(clk),
    .start_stop(start_stop),
    .y(y)
);

initial forever #4 clk = ~clk;

initial begin
    $dumpfile("a2_shift_mult/Verilog/dumps/shifter_top_tb.vcd");
    $dumpvars(0, shifter_top_tb);
    clk = 1'b0; start_stop = 1'b0;
    #16;
    start_stop = 1'b1; // start
    #400;
    start_stop = 1'b0; // stop
    #16;
    $finish;
end

initial begin
    $monitor("start_stop: %b | y: %h", start_stop, y);
end

endmodule
