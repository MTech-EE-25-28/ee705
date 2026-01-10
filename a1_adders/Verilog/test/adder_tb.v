
module adder_tb;

reg [31:0] A;
reg [31:0] B;
reg CIN;
wire [31:0] SUM;
wire COUT;

reg [63:0] test_vectors [0:13];
integer i;

// uncomment the desired adder instantiation
adder #(32) uut (
    .A(A), .B(B), .CIN(CIN),
    .SUM(SUM), .COUT(COUT)
);

// cla_adder #(32) uut (
//     .A(A), .B(B), .CIN(CIN),
//     .SUM(SUM), .COUT(COUT)
// );

// bk_adder #(32) uut (
//     .A(A), .B(B), .CIN(CIN),
//     .SUM(SUM), .COUT(COUT)
// );

initial begin
    $dumpfile("dumps/adder_tb.vcd");
    $dumpvars(0, adder_tb);
    // basic test cases
    A = 32'd15; B = 32'd10; CIN = 1'b0; #10;
    A = 32'd100; B = 32'd50; CIN = 1'b0; #10;
    A = 32'd0; B = 32'd1; CIN = 1'b0; #10;
    A = 32'd25; B = 32'd25; CIN = 1'b0; #10;
    A = 32'd5; B = 32'd3; CIN = 1'b1; #10;
    A = 32'd100; B = 32'd50; CIN = 1'b1; #10;
    A = 32'd0; B = 32'd1; CIN = 1'b1; #10;
    A = 32'd25; B = 32'd25; CIN = 1'b1; #10;
    // given test vectors
    test_vectors[ 0] = 64'd7653632258061;
    test_vectors[ 1] = 64'd2310692405260;
    test_vectors[ 2] = 64'd77309411353;
    test_vectors[ 3] = 64'd68719476741;
    test_vectors[ 4] = 64'd433791696916;
    test_vectors[ 5] = 64'd7653632258061;
    test_vectors[ 6] = 64'd2310692405260;
    test_vectors[ 7] = 64'd77309411353;
    test_vectors[ 8] = 64'd68719476741;
    test_vectors[ 9] = 64'd433791696916;
    test_vectors[10] = 64'd7653632258061;
    test_vectors[11] = 64'd2310692405260;
    test_vectors[12] = 64'd77309411353;
    test_vectors[13] = 64'd68719476741;

    for (i = 0; i < 14; i = i + 1) begin
        {A, B} = test_vectors[i];
        CIN = 1'b0;
        #10;
    end
    
    for (i = 0; i < 14; i = i + 1) begin
        {A, B} = test_vectors[i];
        CIN = 1'b1;
        #10;
    end
    $finish;
end

initial begin
    $monitor("A = %d, B = %d, CIN = %d => SUM = %d, COUT = %d", A, B, CIN, SUM, COUT);
end

endmodule
