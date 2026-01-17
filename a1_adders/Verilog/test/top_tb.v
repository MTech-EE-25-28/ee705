
module top_tb;

reg clk;
reg start_stop;
reg add_sub; // 0 for add, 1 for sub
// reg [63:0] din;
wire [31:0] sum;
wire cout;

top uut (
    .clk(clk),
    .start_stop(start_stop),
    .add_sub(add_sub),
    // .din(din),
    .sum(sum),
    .cout(cout)
);

initial forever #5 clk = ~clk;

initial begin
    $dumpfile("a1_adders/Verilog/dumps/top_tb.vcd");
    $dumpvars(0, top_tb);
    clk = 1'b0;
    start_stop = 1'b0;
    add_sub = 1'b0;
    // din = 64'd0;
    #10;
    start_stop = 1'b1; // start
    #200;
    start_stop = 1'b0; // stop
    #20;
    add_sub = 1'b1; // change to subtract
    #10;
    start_stop = 1'b1; // start
    #200;
    start_stop = 1'b0; // stop
    #20;
    $finish;
end

initial begin
    $monitor("start_stop: %b | add_sub: %b | sum: %d | cout: %b", start_stop, add_sub, sum, cout);
end

endmodule
