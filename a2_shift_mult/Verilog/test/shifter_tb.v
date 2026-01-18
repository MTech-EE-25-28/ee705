`timescale 1ns/1ps
module shifter_tb;

reg [7:0] a;
reg [2:0] shamt;
reg direction;
wire [7:0] y;

reg [11:0] test_vectors [0:31];
integer i;

// uncomment the desired shifter instantiation
// simple_shifter #(8, 3) uut (
//     .a(a), .shamt(shamt), .direction(direction),
//     .y(y)
// );

barrel_shifter #(8, 3) uut (
    .a(a), .shamt(shamt), .direction(direction),
    .y(y)
);

initial begin
    $dumpfile("a2_shift_mult/Verilog/dumps/shifter_tb.vcd");
    $dumpvars(0, shifter_tb);
    {a, shamt, direction} = 0; #7; // target correct timing based on board
    // Comprehensive test vectors for logical shifter (left and right)
    // Format: {a[7:0], shamt[2:0], direction[0]} = 12 bits total
    // direction: 0 = left shift, 1 = right shift
    
    // Test Case 1: Shift by 0 (no shift)
    test_vectors[ 0] = {8'b10101010, 3'd0, 1'b0};  // 0xAA << 0 = 0xAA
    test_vectors[ 1] = {8'b10101010, 3'd0, 1'b1};  // 0xAA >> 0 = 0xAA
    
    // Test Case 2: Shift by 1
    test_vectors[ 2] = {8'b10101010, 3'd1, 1'b0};  // 0xAA << 1 = 0x54
    test_vectors[ 3] = {8'b10101010, 3'd1, 1'b1};  // 0xAA >> 1 = 0x55
    
    // Test Case 3: Shift by 2
    test_vectors[ 4] = {8'b11110000, 3'd2, 1'b0};  // 0xF0 << 2 = 0xC0
    test_vectors[ 5] = {8'b11110000, 3'd2, 1'b1};  // 0xF0 >> 2 = 0x3C
    
    // Test Case 4: Shift by 3
    test_vectors[ 6] = {8'b11111111, 3'd3, 1'b0};  // 0xFF << 3 = 0xF8
    test_vectors[ 7] = {8'b11111111, 3'd3, 1'b1};  // 0xFF >> 3 = 0x1F
    
    // Test Case 5: Shift by 4
    test_vectors[ 8] = {8'b10101010, 3'd4, 1'b0};  // 0xAA << 4 = 0xA0
    test_vectors[ 9] = {8'b10101010, 3'd4, 1'b1};  // 0xAA >> 4 = 0x0A
    
    // Test Case 6: Shift by 5
    test_vectors[10] = {8'b11001100, 3'd5, 1'b0};  // 0xCC << 5 = 0x80
    test_vectors[11] = {8'b11001100, 3'd5, 1'b1};  // 0xCC >> 5 = 0x06
    
    // Test Case 7: Shift by 6
    test_vectors[12] = {8'b01010101, 3'd6, 1'b0};  // 0x55 << 6 = 0x40
    test_vectors[13] = {8'b01010101, 3'd6, 1'b1};  // 0x55 >> 6 = 0x01
    
    // Test Case 8: Shift by 7 (maximum shift)
    test_vectors[14] = {8'b11111111, 3'd7, 1'b0};  // 0xFF << 7 = 0x80
    test_vectors[15] = {8'b11111111, 3'd7, 1'b1};  // 0xFF >> 7 = 0x01
    
    // Edge cases: All zeros
    test_vectors[16] = {8'b00000000, 3'd3, 1'b0};  // 0x00 << 3 = 0x00
    test_vectors[17] = {8'b00000000, 3'd3, 1'b1};  // 0x00 >> 3 = 0x00
    
    // Edge cases: Single bit set at different positions
    test_vectors[18] = {8'b00000001, 3'd3, 1'b0};  // 0x01 << 3 = 0x08
    test_vectors[19] = {8'b10000000, 3'd3, 1'b1};  // 0x80 >> 3 = 0x10
    
    // Random test patterns
    test_vectors[20] = {8'b01100110, 3'd2, 1'b0};  // 0x66 << 2 = 0x98
    test_vectors[21] = {8'b01100110, 3'd2, 1'b1};  // 0x66 >> 2 = 0x19
    test_vectors[22] = {8'b10011001, 3'd4, 1'b0};  // 0x99 << 4 = 0x90
    test_vectors[23] = {8'b10011001, 3'd4, 1'b1};  // 0x99 >> 4 = 0x09
    
    // Additional corner cases
    test_vectors[24] = {8'b00001111, 3'd4, 1'b0};  // 0x0F << 4 = 0xF0
    test_vectors[25] = {8'b11110000, 3'd4, 1'b1};  // 0xF0 >> 4 = 0x0F
    test_vectors[26] = {8'b10101100, 3'd5, 1'b0};  // 0xAC << 5 = 0x80
    test_vectors[27] = {8'b10101100, 3'd5, 1'b1};  // 0xAC >> 5 = 0x05
    
    // Maximum values with various shifts
    test_vectors[28] = {8'b11111111, 3'd1, 1'b0};  // 0xFF << 1 = 0xFE
    test_vectors[29] = {8'b11111111, 3'd1, 1'b1};  // 0xFF >> 1 = 0x7F
    test_vectors[30] = {8'b01111111, 3'd6, 1'b0};  // 0x7F << 6 = 0xC0
    test_vectors[31] = {8'b11111110, 3'd6, 1'b1};  // 0xFE >> 6 = 0x03

    for (i = 0; i < 32; i = i + 1) begin
        {a, shamt, direction} = test_vectors[i];
        #7;
    end
    $finish;
end

initial begin
    $monitor("a = %h, shamt = %d, direction = %d => y = %h", a, shamt, direction, y);
end

endmodule
