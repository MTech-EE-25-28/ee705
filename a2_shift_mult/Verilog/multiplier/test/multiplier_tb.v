`timescale 1ns/1ps
module multiplier_tb;

reg signed [15:0] a;
reg signed [15:0] b;
wire signed [31:0] product;

reg [31:0] test_vectors [0:27];
integer i;

// uncomment the desired multiplier instantiation
// simple_multiplier #(16) uut (
//     .a(a), .b(b),
//     .product(product)
// );

dadda_multiplier #(16) uut (
    .a(a), .b(b),
    .product(product)
);

initial begin
    $dumpfile("a2_shift_mult/Verilog/dumps/multiplier_tb.vcd");
    $dumpvars(0, multiplier_tb);
    {a, b} = 0; #10; // target correct timing based on board
    // Test Case 1: Positive × Positive (small values)
    test_vectors[ 0] = {16'd5, 16'd3};           // 5 × 3 = 15
    test_vectors[ 1] = {16'd10, 16'd7};          // 10 × 7 = 70
    test_vectors[ 2] = {16'd15, 16'd12};         // 15 × 12 = 180
    
    // Test Case 2: Positive × Negative
    test_vectors[ 3] = {16'd8, -16'd4};          // 8 × (-4) = -32
    test_vectors[ 4] = {16'd100, -16'd50};       // 100 × (-50) = -5000
    test_vectors[ 5] = {16'd255, -16'd3};        // 255 × (-3) = -765
    
    // Test Case 3: Negative × Positive
    test_vectors[ 6] = {-16'd6, 16'd9};          // (-6) × 9 = -54
    test_vectors[ 7] = {-16'd25, 16'd40};        // (-25) × 40 = -1000
    test_vectors[ 8] = {-16'd128, 16'd2};        // (-128) × 2 = -256
    
    // Test Case 4: Negative × Negative
    test_vectors[ 9] = {-16'd7, -16'd8};         // (-7) × (-8) = 56
    test_vectors[10] = {-16'd20, -16'd15};       // (-20) × (-15) = 300
    test_vectors[11] = {-16'd100, -16'd30};      // (-100) × (-30) = 3000
    
    // Test Case 5: Multiplication by 0
    test_vectors[12] = {16'd0, 16'd1000};        // 0 × 1000 = 0
    test_vectors[13] = {16'd5000, 16'd0};        // 5000 × 0 = 0
    test_vectors[14] = {-16'd999, 16'd0};        // (-999) × 0 = 0
    
    // Test Case 6: Multiplication by 1 and -1
    test_vectors[15] = {16'd123, 16'd1};         // 123 × 1 = 123
    test_vectors[16] = {16'd456, -16'd1};        // 456 × (-1) = -456
    test_vectors[17] = {-16'd789, 16'd1};        // (-789) × 1 = -789
    test_vectors[18] = {-16'd321, -16'd1};       // (-321) × (-1) = 321
    
    // Test Case 7: Powers of 2 (efficient shifts)
    test_vectors[19] = {16'd7, 16'd8};           // 7 × 8 = 56
    test_vectors[20] = {16'd15, 16'd16};         // 15 × 16 = 240
    test_vectors[21] = {-16'd5, 16'd32};         // (-5) × 32 = -160
    
    // Test Case 8: Large positive values
    test_vectors[22] = {16'd1000, 16'd500};      // 1000 × 500 = 500000
    test_vectors[23] = {16'd255, 16'd255};       // 255 × 255 = 65025
    
    // Test Case 9: Edge cases - maximum/minimum values
    test_vectors[24] = {16'd32767, 16'd1};       // MAX_POS × 1 = 32767
    test_vectors[25] = {-16'd32768, 16'd1};      // MIN_NEG × 1 = -32768
    test_vectors[26] = {16'd32767, 16'd2};       // MAX_POS × 2 = 65534
    test_vectors[27] = {-16'd32768, -16'd1};     // MIN_NEG × (-1) = 32768

    for (i = 0; i < 28; i = i + 1) begin
        {a, b} = test_vectors[i];
        // $display("Test %0d: a = %b, b = %b", i, a, b);
        #20;
    end
    $finish;
end

initial begin
    $monitor("a = %d, b = %d => product = %d", a, b, product);
end

endmodule
