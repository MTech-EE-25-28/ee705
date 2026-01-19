
module dadda_multiplier #(parameter WIDTH=16) (
    input  [WIDTH-1:0] a,
    input  [WIDTH-1:0] b,
    output [2*WIDTH-1:0] product
);

// signed multiplication handling
wire [WIDTH-1:0] ac = a[WIDTH-1] ? ~a + 1 : a;
wire [WIDTH-1:0] bc = b[WIDTH-1] ? ~b + 1 : b;

wire result_sign = a[WIDTH-1] ^ b[WIDTH-1];

wire [WIDTH-1:0] PP [0:WIDTH-1];
genvar i, j;
// Generate partial products
generate
    for (i = 0; i < WIDTH; i = i + 1) begin : gen_partial_products
        for (j = 0; j < WIDTH; j = j + 1) begin : gen_bits
            assign PP[i][j] = ac[j] & bc[i];
        end
    end
endgenerate

// Dadda reduction stages
// Refer to the link below for the Dadda reduction stage details
// https://docs.google.com/spreadsheets/d/e/2PACX-1vS4fqf7yDcBS-re28eR3QRD31QiURg5WYzNgis3KAKJHeaa_xbbi2j98KmsmqbxE0j1IybLdr4DnjsX/pubhtml

// Stage 1: Reduce to at most 13 bits per column
wire [11:0] s1, c1;

half_adder s1ha13_1 (.a(PP[0][13]), .b(PP[1][12]), .sum(s1[0]), .carry(c1[0]));

full_adder s1fa14_1 (.a(PP[0][14]), .b(PP[1][13]), .cin(PP[2][12]), .sum(s1[1]), .carry(c1[1]));
half_adder s1ha14_1 (.a(PP[3][11]), .b(PP[4][10]), .sum(s1[2]), .carry(c1[2]));

full_adder s1fa15_1 (.a(PP[0][15]), .b(PP[1][14]), .cin(PP[2][13]), .sum(s1[3]), .carry(c1[3]));
full_adder s1fa15_2 (.a(PP[3][12]), .b(PP[4][11]), .cin(PP[5][10]), .sum(s1[4]), .carry(c1[4]));
half_adder s1ha15_1 (.a(PP[6][9]), .b(PP[7][ 8]), .sum(s1[5]), .carry(c1[5]));

full_adder s1fa16_1 (.a(PP[15][1]), .b(PP[1][15]), .cin(PP[2][14]), .sum(s1[6]), .carry(c1[6]));
full_adder s1fa16_2 (.a(PP[3][13]), .b(PP[4][12]), .cin(PP[5][11]), .sum(s1[7]), .carry(c1[7]));
half_adder s1ha16_1 (.a(PP[6][10]), .b(PP[7][9]), .sum(s1[8]), .carry(c1[8]));

full_adder s1fa17_1 (.a(PP[14][3]), .b(PP[15][2]), .cin(PP[2][15]), .sum(s1[9]), .carry(c1[9]));
full_adder s1fa17_2 (.a(PP[3][14]), .b(PP[4][13]), .cin(PP[5][12]), .sum(s1[10]), .carry(c1[10]));

full_adder s1fa18_1 (.a(PP[13][5]), .b(PP[14][4]), .cin(PP[15][3]), .sum(s1[11]), .carry(c1[11]));

// stage 2: Reduce to at most 9 bits per column
wire [43:0] s2, c2;

half_adder s2ha09_1 (.a(PP[0][9]), .b(PP[1][8]), .sum(s2[0]), .carry(c2[0]));

full_adder s2fa10_1 (.a(PP[0][10]), .b(PP[1][9]), .cin(PP[2][8]), .sum(s2[1]), .carry(c2[1]));
half_adder s2ha10_1 (.a(PP[3][7]), .b(PP[4][6]), .sum(s2[2]), .carry(c2[2]));

full_adder s2fa11_1 (.a(PP[0][11]), .b(PP[1][10]), .cin(PP[2][9]), .sum(s2[3]), .carry(c2[3]));
full_adder s2fa11_2 (.a(PP[3][8]), .b(PP[4][7]), .cin(PP[5][6]), .sum(s2[4]), .carry(c2[4]));
half_adder s2ha11_1 (.a(PP[6][5]), .b(PP[7][4]), .sum(s2[5]), .carry(c2[5]));

full_adder s2fa12_1 (.a(PP[0][12]), .b(PP[1][11]), .cin(PP[2][10]), .sum(s2[6]), .carry(c2[6]));
full_adder s2fa12_2 (.a(PP[3][9]), .b(PP[4][8]), .cin(PP[5][7]), .sum(s2[7]), .carry(c2[7]));
full_adder s2fa12_3 (.a(PP[6][6]), .b(PP[7][5]), .cin(PP[8][4]), .sum(s2[8]), .carry(c2[8]));
half_adder s2ha12_1 (.a(PP[9][3]), .b(PP[10][2]), .sum(s2[9]), .carry(c2[9]));

full_adder s2fa13_1 (.a(s1[0]), .b(PP[2][11]), .cin(PP[3][10]), .sum(s2[10]), .carry(c2[10]));
full_adder s2fa13_2 (.a(PP[4][9]), .b(PP[5][8]), .cin(PP[6][7]), .sum(s2[11]), .carry(c2[11]));
full_adder s2fa13_3 (.a(PP[7][6]), .b(PP[8][5]), .cin(PP[9][4]), .sum(s2[12]), .carry(c2[12]));
full_adder s2fa13_4 (.a(PP[10][3]), .b(PP[11][2]), .cin(PP[12][1]), .sum(s2[13]), .carry(c2[13]));

full_adder s2fa14_1 (.a(s1[1]), .b(s1[2]), .cin(PP[5][9]), .sum(s2[14]), .carry(c2[14]));
full_adder s2fa14_2 (.a(PP[6][8]), .b(PP[7][7]), .cin(PP[8][6]), .sum(s2[15]), .carry(c2[15]));
full_adder s2fa14_3 (.a(PP[9][5]), .b(PP[10][4]), .cin(PP[11][3]), .sum(s2[16]), .carry(c2[16]));
full_adder s2fa14_4 (.a(PP[12][2]), .b(PP[13][1]), .cin(PP[14][0]), .sum(s2[17]), .carry(c2[17]));

full_adder s2fa15_1 (.a(s1[3]), .b(s1[4]), .cin(s1[5]), .sum(s2[18]), .carry(c2[18]));
full_adder s2fa15_2 (.a(PP[8][7]), .b(PP[9][6]), .cin(PP[10][5]), .sum(s2[19]), .carry(c2[19]));
full_adder s2fa15_3 (.a(PP[11][4]), .b(PP[12][3]), .cin(PP[13][2]), .sum(s2[20]), .carry(c2[20]));
full_adder s2fa15_4 (.a(PP[14][1]), .b(PP[15][0]), .cin(c1[1]), .sum(s2[21]), .carry(c2[21]));

full_adder s2fa16_1 (.a(s1[6]), .b(s1[7]), .cin(s1[8]), .sum(s2[22]), .carry(c2[22]));
full_adder s2fa16_2 (.a(PP[8][8]), .b(PP[9][7]), .cin(PP[10][6]), .sum(s2[23]), .carry(c2[23]));
full_adder s2fa16_3 (.a(PP[11][5]), .b(PP[12][4]), .cin(PP[13][3]), .sum(s2[24]), .carry(c2[24]));
full_adder s2fa16_4 (.a(PP[14][2]), .b(c1[3]), .cin(c1[4]), .sum(s2[25]), .carry(c2[25]));

full_adder s2fa17_1 (.a(s1[9]), .b(s1[10]), .cin(PP[6][11]), .sum(s2[26]), .carry(c2[26]));
full_adder s2fa17_2 (.a(PP[7][10]), .b(PP[8][9]), .cin(PP[9][8]), .sum(s2[27]), .carry(c2[27]));
full_adder s2fa17_3 (.a(PP[10][7]), .b(PP[11][6]), .cin(PP[12][5]), .sum(s2[28]), .carry(c2[28]));
full_adder s2fa17_4 (.a(PP[13][4]), .b(c1[6]), .cin(c1[7]), .sum(s2[29]), .carry(c2[29]));

full_adder s2fa18_1 (.a(s1[11]), .b(PP[3][15]), .cin(PP[4][14]), .sum(s2[30]), .carry(c2[30]));
full_adder s2fa18_2 (.a(PP[5][13]), .b(PP[6][12]), .cin(PP[7][11]), .sum(s2[31]), .carry(c2[31]));
full_adder s2fa18_3 (.a(PP[8][10]), .b(PP[9][9]), .cin(PP[10][8]), .sum(s2[32]), .carry(c2[32]));
full_adder s2fa18_4 (.a(PP[11][7]), .b(PP[12][6]), .cin(c1[9]), .sum(s2[33]), .carry(c2[33]));

full_adder s2fa19_1 (.a(PP[12][7]), .b(PP[13][6]), .cin(PP[14][5]), .sum(s2[34]), .carry(c2[34]));
full_adder s2fa19_2 (.a(PP[15][4]), .b(PP[4][15]), .cin(PP[5][14]), .sum(s2[35]), .carry(c2[35]));
full_adder s2fa19_3 (.a(PP[6][13]), .b(PP[7][12]), .cin(PP[8][11]), .sum(s2[36]), .carry(c2[36]));
full_adder s2fa19_4 (.a(PP[9][10]), .b(PP[10][9]), .cin(PP[11][8]), .sum(s2[37]), .carry(c2[37]));

full_adder s2fa20_1 (.a(PP[11][9]), .b(PP[12][8]), .cin(PP[13][7]), .sum(s2[38]), .carry(c2[38]));
full_adder s2fa20_2 (.a(PP[14][6]), .b(PP[15][5]), .cin(PP[5][15]), .sum(s2[39]), .carry(c2[39]));
full_adder s2fa20_3 (.a(PP[6][14]), .b(PP[7][13]), .cin(PP[8][12]), .sum(s2[40]), .carry(c2[40]));

full_adder s2fa21_1 (.a(PP[10][11]), .b(PP[11][10]), .cin(PP[12][9]), .sum(s2[41]), .carry(c2[41]));
full_adder s2fa21_2 (.a(PP[13][8]), .b(PP[14][7]), .cin(PP[15][6]), .sum(s2[42]), .carry(c2[42]));

full_adder s2fa22_1 (.a(PP[9][13]), .b(PP[10][12]), .cin(PP[11][11]), .sum(s2[43]), .carry(c2[43]));

// stage 3: Reduce to at most 6 bits per column
wire [53:0] s3, c3;

half_adder s3fa06_1 (.a(PP[0][6]), .b(PP[1][5]), .sum(s3[0]), .carry(c3[0]));

full_adder s3fa07_1 (.a(PP[0][7]), .b(PP[1][6]), .cin(PP[2][5]), .sum(s3[1]), .carry(c3[1]));
half_adder s3ha07_1 (.a(PP[3][4]), .b(PP[4][3]), .sum(s3[2]), .carry(c3[2]));

full_adder s3fa08_1 (.a(PP[0][8]), .b(PP[1][7]), .cin(PP[2][6]), .sum(s3[3]), .carry(c3[3]));
full_adder s3fa08_2 (.a(PP[3][5]), .b(PP[4][4]), .cin(PP[5][3]), .sum(s3[4]), .carry(c3[4]));
half_adder s3ha08_1 (.a(PP[6][2]), .b(PP[7][1]), .sum(s3[5]), .carry(c3[5]));

full_adder s3fa09_1 (.a(s2[0]), .b(PP[2][7]), .cin(PP[3][6]), .sum(s3[6]), .carry(c3[6]));
full_adder s3fa09_2 (.a(PP[4][5]), .b(PP[5][4]), .cin(PP[6][3]), .sum(s3[7]), .carry(c3[7]));
full_adder s3fa09_3 (.a(PP[7][2]), .b(PP[8][1]), .cin(PP[9][0]), .sum(s3[8]), .carry(c3[8]));

full_adder s3fa10_1 (.a(s2[1]), .b(s2[2]), .cin(PP[5][5]), .sum(s3[9]), .carry(c3[9]));
full_adder s3fa10_2 (.a(PP[6][4]), .b(PP[7][3]), .cin(PP[8][2]), .sum(s3[10]), .carry(c3[10]));
full_adder s3fa10_3 (.a(PP[9][1]), .b(PP[10][0]), .cin(c2[0]), .sum(s3[11]), .carry(c3[11]));

full_adder s3fa11_1 (.a(s2[3]), .b(s2[4]), .cin(s2[5]), .sum(s3[12]), .carry(c3[12]));
full_adder s3fa11_2 (.a(PP[8][3]), .b(PP[9][2]), .cin(PP[10][1]), .sum(s3[13]), .carry(c3[13]));
full_adder s3fa11_3 (.a(PP[11][0]), .b(c2[1]), .cin(c2[2]), .sum(s3[14]), .carry(c3[14]));

full_adder s3fa12_1 (.a(s2[6]), .b(s2[7]), .cin(s2[8]), .sum(s3[15]), .carry(c3[15]));
full_adder s3fa12_2 (.a(s2[9]), .b(PP[11][1]), .cin(PP[12][0]), .sum(s3[16]), .carry(c3[16]));
full_adder s3fa12_3 (.a(c2[3]), .b(c2[4]), .cin(c2[5]), .sum(s3[17]), .carry(c3[17]));

full_adder s3fa13_1 (.a(s2[10]), .b(s2[11]), .cin(s2[12]), .sum(s3[18]), .carry(c3[18]));
full_adder s3fa13_2 (.a(s2[13]), .b(PP[13][0]), .cin(c2[6]), .sum(s3[19]), .carry(c3[19]));
full_adder s3fa13_3 (.a(c2[7]), .b(c2[8]), .cin(c2[9]), .sum(s3[20]), .carry(c3[20]));

full_adder s3fa14_1 (.a(s2[14]), .b(s2[15]), .cin(s2[16]), .sum(s3[21]), .carry(c3[21]));
full_adder s3fa14_2 (.a(s2[17]), .b(c1[0]), .cin(c2[10]), .sum(s3[22]), .carry(c3[22]));
full_adder s3fa14_3 (.a(c2[11]), .b(c2[12]), .cin(c2[13]), .sum(s3[23]), .carry(c3[23]));

full_adder s3fa15_1 (.a(s2[18]), .b(s2[19]), .cin(s2[20]), .sum(s3[24]), .carry(c3[24]));
full_adder s3fa15_2 (.a(s2[21]), .b(c1[2]), .cin(c2[14]), .sum(s3[25]), .carry(c3[25]));
full_adder s3fa15_3 (.a(c2[15]), .b(c2[16]), .cin(c2[17]), .sum(s3[26]), .carry(c3[26]));

full_adder s3fa16_1 (.a(s2[22]), .b(s2[23]), .cin(s2[24]), .sum(s3[27]), .carry(c3[27]));
full_adder s3fa16_2 (.a(s2[25]), .b(c1[5]), .cin(c2[18]), .sum(s3[28]), .carry(c3[28]));
full_adder s3fa16_3 (.a(c2[19]), .b(c2[20]), .cin(c2[21]), .sum(s3[29]), .carry(c3[29]));

full_adder s3fa17_1 (.a(s2[26]), .b(s2[27]), .cin(s2[28]), .sum(s3[30]), .carry(c3[30]));
full_adder s3fa17_2 (.a(s2[29]), .b(c1[8]), .cin(c2[22]), .sum(s3[31]), .carry(c3[31]));
full_adder s3fa17_3 (.a(c2[23]), .b(c2[24]), .cin(c2[25]), .sum(s3[32]), .carry(c3[32]));

full_adder s3fa18_1 (.a(s2[30]), .b(s2[31]), .cin(s2[32]), .sum(s3[33]), .carry(c3[33]));
full_adder s3fa18_2 (.a(s2[33]), .b(c1[10]), .cin(c2[26]), .sum(s3[34]), .carry(c3[34]));
full_adder s3fa18_3 (.a(c2[27]), .b(c2[28]), .cin(c2[29]), .sum(s3[35]), .carry(c3[35]));

full_adder s3fa19_1 (.a(s2[34]), .b(s2[35]), .cin(s2[36]), .sum(s3[36]), .carry(c3[36]));
full_adder s3fa19_2 (.a(s2[37]), .b(c1[11]), .cin(c2[30]), .sum(s3[37]), .carry(c3[37]));
full_adder s3fa19_3 (.a(c2[31]), .b(c2[32]), .cin(c2[33]), .sum(s3[38]), .carry(c3[38]));

full_adder s3fa20_1 (.a(s2[38]), .b(s2[39]), .cin(s2[40]), .sum(s3[39]), .carry(c3[39]));
full_adder s3fa20_2 (.a(PP[9][11]), .b(PP[10][10]), .cin(c2[34]), .sum(s3[40]), .carry(c3[40]));
full_adder s3fa20_3 (.a(c2[35]), .b(c2[36]), .cin(c2[37]), .sum(s3[41]), .carry(c3[41]));

full_adder s3fa21_1 (.a(s2[41]), .b(s2[42]), .cin(PP[6][15]), .sum(s3[42]), .carry(c3[42]));
full_adder s3fa21_2 (.a(PP[7][14]), .b(PP[8][13]), .cin(PP[9][12]), .sum(s3[43]), .carry(c3[43]));
full_adder s3fa21_3 (.a(c2[38]), .b(c2[39]), .cin(c2[40]), .sum(s3[44]), .carry(c3[44]));

full_adder s3fa22_1 (.a(s2[43]), .b(PP[12][10]), .cin(PP[13][9]), .sum(s3[45]), .carry(c3[45]));
full_adder s3fa22_2 (.a(PP[14][8]), .b(PP[15][7]), .cin(PP[7][15]), .sum(s3[46]), .carry(c3[46]));
full_adder s3fa22_3 (.a(PP[8][14]), .b(c2[41]), .cin(c2[42]), .sum(s3[47]), .carry(c3[47]));

full_adder s3fa23_1 (.a(PP[9][14]), .b(PP[10][13]), .cin(PP[11][12]), .sum(s3[48]), .carry(c3[48]));
full_adder s3fa23_2 (.a(PP[12][11]), .b(PP[13][10]), .cin(PP[14][9]), .sum(s3[49]), .carry(c3[49]));
full_adder s3fa23_3 (.a(PP[15][8]), .b(PP[8][15]), .cin(c2[43]), .sum(s3[50]), .carry(c3[50]));

full_adder s3fa24_1 (.a(PP[9][15]), .b(PP[10][14]), .cin(PP[11][13]), .sum(s3[51]), .carry(c3[51]));
full_adder s3fa24_2 (.a(PP[12][12]), .b(PP[13][11]), .cin(PP[14][10]), .sum(s3[52]), .carry(c3[52]));

full_adder s3fa25_1 (.a(PP[10][15]), .b(PP[11][14]), .cin(PP[12][13]), .sum(s3[53]), .carry(c3[53]));

// stage 4: Reduce to at most 4 bits per column
wire [45:0] s4, c4;

half_adder s4ha04_1 (.a(PP[0][4]), .b(PP[1][3]), .sum(s4[0]), .carry(c4[0]));

full_adder s4fa05_1 (.a(PP[0][5]), .b(PP[1][4]), .cin(PP[2][3]), .sum(s4[1]), .carry(c4[1]));
half_adder s4ha05_1 (.a(PP[3][2]), .b(PP[4][1]), .sum(s4[2]), .carry(c4[2]));

full_adder s4fa06_1 (.a(s3[0]), .b(PP[2][4]), .cin(PP[3][3]), .sum(s4[3]), .carry(c4[3]));
full_adder s4fa06_2 (.a(PP[4][2]), .b(PP[5][1]), .cin(PP[6][0]), .sum(s4[4]), .carry(c4[4]));

full_adder s4fa07_1 (.a(s3[1]), .b(s3[2]), .cin(PP[5][2]), .sum(s4[5]), .carry(c4[5]));
full_adder s4fa07_2 (.a(PP[6][1]), .b(PP[7][0]), .cin(c3[0]), .sum(s4[6]), .carry(c4[6]));

full_adder s4fa08_1 (.a(s3[3]), .b(s3[4]), .cin(s3[5]), .sum(s4[7]), .carry(c4[7]));
full_adder s4fa08_2 (.a(PP[8][0]), .b(c3[1]), .cin(c3[2]), .sum(s4[8]), .carry(c4[8]));

full_adder s4fa09_1 (.a(s3[6]), .b(s3[7]), .cin(s3[8]), .sum(s4[9]), .carry(c4[9]));
full_adder s4fa09_2 (.a(c3[3]), .b(c3[4]), .cin(c3[5]), .sum(s4[10]), .carry(c4[10]));

full_adder s4fa10_1 (.a(s3[9]), .b(s3[10]), .cin(s3[11]), .sum(s4[11]), .carry(c4[11]));
full_adder s4fa10_2 (.a(c3[6]), .b(c3[7]), .cin(c3[8]), .sum(s4[12]), .carry(c4[12]));

full_adder s4fa11_1 (.a(s3[12]), .b(s3[13]), .cin(s3[14]), .sum(s4[13]), .carry(c4[13]));
full_adder s4fa11_2 (.a(c3[9]), .b(c3[10]), .cin(c3[11]), .sum(s4[14]), .carry(c4[14]));

full_adder s4fa12_1 (.a(s3[15]), .b(s3[16]), .cin(s3[17]), .sum(s4[15]), .carry(c4[15]));
full_adder s4fa12_2 (.a(c3[12]), .b(c3[13]), .cin(c3[14]), .sum(s4[16]), .carry(c4[16]));

full_adder s4fa13_1 (.a(s3[18]), .b(s3[19]), .cin(s3[20]), .sum(s4[17]), .carry(c4[17]));
full_adder s4fa13_2 (.a(c3[15]), .b(c3[16]), .cin(c3[17]), .sum(s4[18]), .carry(c4[18]));

full_adder s4fa14_1 (.a(s3[21]), .b(s3[22]), .cin(s3[23]), .sum(s4[19]), .carry(c4[19]));
full_adder s4fa14_2 (.a(c3[18]), .b(c3[19]), .cin(c3[20]), .sum(s4[20]), .carry(c4[20]));

full_adder s4fa15_1 (.a(s3[24]), .b(s3[25]), .cin(s3[26]), .sum(s4[21]), .carry(c4[21]));
full_adder s4fa15_2 (.a(c3[21]), .b(c3[22]), .cin(c3[23]), .sum(s4[22]), .carry(c4[22]));

full_adder s4fa16_1 (.a(s3[27]), .b(s3[28]), .cin(s3[29]), .sum(s4[23]), .carry(c4[23]));
full_adder s4fa16_2 (.a(c3[24]), .b(c3[25]), .cin(c3[26]), .sum(s4[24]), .carry(c4[24]));

full_adder s4fa17_1 (.a(s3[30]), .b(s3[31]), .cin(s3[32]), .sum(s4[25]), .carry(c4[25]));
full_adder s4fa17_2 (.a(c3[27]), .b(c3[28]), .cin(c3[29]), .sum(s4[26]), .carry(c4[26]));

full_adder s4fa18_1 (.a(s3[33]), .b(s3[34]), .cin(s3[35]), .sum(s4[27]), .carry(c4[27]));
full_adder s4fa18_2 (.a(c3[30]), .b(c3[31]), .cin(c3[32]), .sum(s4[28]), .carry(c4[28]));

full_adder s4fa19_1 (.a(s3[36]), .b(s3[37]), .cin(s3[38]), .sum(s4[29]), .carry(c4[29]));
full_adder s4fa19_2 (.a(c3[33]), .b(c3[34]), .cin(c3[35]), .sum(s4[30]), .carry(c4[30]));

full_adder s4fa20_1 (.a(s3[39]), .b(s3[40]), .cin(s3[41]), .sum(s4[31]), .carry(c4[31]));
full_adder s4fa20_2 (.a(c3[36]), .b(c3[37]), .cin(c3[38]), .sum(s4[32]), .carry(c4[32]));

full_adder s4fa21_1 (.a(s3[42]), .b(s3[43]), .cin(s3[44]), .sum(s4[33]), .carry(c4[33]));
full_adder s4fa21_2 (.a(c3[39]), .b(c3[40]), .cin(c3[41]), .sum(s4[34]), .carry(c4[34]));

full_adder s4fa22_1 (.a(s3[45]), .b(s3[46]), .cin(s3[47]), .sum(s4[35]), .carry(c4[35]));
full_adder s4fa22_2 (.a(c3[42]), .b(c3[43]), .cin(c3[44]), .sum(s4[36]), .carry(c4[36]));

full_adder s4fa23_1 (.a(s3[48]), .b(s3[49]), .cin(s3[50]), .sum(s4[37]), .carry(c4[37]));
full_adder s4fa23_2 (.a(c3[45]), .b(c3[46]), .cin(c3[47]), .sum(s4[38]), .carry(c4[38]));

full_adder s4fa24_1 (.a(s3[51]), .b(s3[52]), .cin(PP[15][9]), .sum(s4[39]), .carry(c4[39]));
full_adder s4fa24_2 (.a(c3[48]), .b(c3[49]), .cin(c3[50]), .sum(s4[40]), .carry(c4[40]));

full_adder s4fa25_1 (.a(s3[53]), .b(PP[13][12]), .cin(PP[14][11]), .sum(s4[41]), .carry(c4[41]));
full_adder s4fa25_2 (.a(PP[15][10]), .b(c3[51]), .cin(c3[52]), .sum(s4[42]), .carry(c4[42]));

full_adder s4fa26_1 (.a(PP[11][15]), .b(PP[12][14]), .cin(PP[13][13]), .sum(s4[43]), .carry(c4[43]));
full_adder s4fa26_2 (.a(PP[14][12]), .b(PP[15][11]), .cin(c3[53]), .sum(s4[44]), .carry(c4[44]));

full_adder s4fa27_1 (.a(PP[12][15]), .b(PP[13][14]), .cin(PP[14][13]), .sum(s4[45]), .carry(c4[45]));

// stage 5: Reduce to at most 3 bits per column
wire [25:0] s5, c5;

half_adder s5ha03_1 (.a(PP[0][3]), .b(PP[1][2]), .sum(s5[0]), .carry(c5[0]));
full_adder s5fa04_1 (.a(s4[0]), .b(PP[2][2]), .cin(PP[3][1]), .sum(s5[1]), .carry(c5[1]));
full_adder s5fa05_1 (.a(s4[1]), .b(s4[2]), .cin(PP[5][0]), .sum(s5[2]), .carry(c5[2]));
full_adder s5fa06_1 (.a(s4[3]), .b(s4[4]), .cin(c4[1]), .sum(s5[3]), .carry(c5[3]));
full_adder s5fa07_1 (.a(s4[5]), .b(s4[6]), .cin(c4[3]), .sum(s5[4]), .carry(c5[4]));
full_adder s5fa08_1 (.a(s4[7]), .b(s4[8]), .cin(c4[5]), .sum(s5[5]), .carry(c5[5]));
full_adder s5fa09_1 (.a(s4[9]), .b(s4[10]), .cin(c4[7]), .sum(s5[6]), .carry(c5[6]));
full_adder s5fa10_1 (.a(s4[11]), .b(s4[12]), .cin(c4[9]), .sum(s5[7]), .carry(c5[7]));
full_adder s5fa11_1 (.a(s4[13]), .b(s4[14]), .cin(c4[11]), .sum(s5[8]), .carry(c5[8]));
full_adder s5fa12_1 (.a(s4[15]), .b(s4[16]), .cin(c4[13]), .sum(s5[9]), .carry(c5[9]));
full_adder s5fa13_1 (.a(s4[17]), .b(s4[18]), .cin(c4[15]), .sum(s5[10]), .carry(c5[10]));
full_adder s5fa14_1 (.a(s4[19]), .b(s4[20]), .cin(c4[17]), .sum(s5[11]), .carry(c5[11]));
full_adder s5fa15_1 (.a(s4[21]), .b(s4[22]), .cin(c4[19]), .sum(s5[12]), .carry(c5[12]));
full_adder s5fa16_1 (.a(s4[23]), .b(s4[24]), .cin(c4[21]), .sum(s5[13]), .carry(c5[13]));
full_adder s5fa17_1 (.a(s4[25]), .b(s4[26]), .cin(c4[23]), .sum(s5[14]), .carry(c5[14]));
full_adder s5fa18_1 (.a(s4[27]), .b(s4[28]), .cin(c4[25]), .sum(s5[15]), .carry(c5[15]));
full_adder s5fa19_1 (.a(s4[29]), .b(s4[30]), .cin(c4[27]), .sum(s5[16]), .carry(c5[16]));
full_adder s5fa20_1 (.a(s4[31]), .b(s4[32]), .cin(c4[29]), .sum(s5[17]), .carry(c5[17]));
full_adder s5fa21_1 (.a(s4[33]), .b(s4[34]), .cin(c4[31]), .sum(s5[18]), .carry(c5[18]));
full_adder s5fa22_1 (.a(s4[35]), .b(s4[36]), .cin(c4[33]), .sum(s5[19]), .carry(c5[19]));
full_adder s5fa23_1 (.a(s4[37]), .b(s4[38]), .cin(c4[35]), .sum(s5[20]), .carry(c5[20]));
full_adder s5fa24_1 (.a(s4[39]), .b(s4[40]), .cin(c4[37]), .sum(s5[21]), .carry(c5[21]));
full_adder s5fa25_1 (.a(s4[41]), .b(s4[42]), .cin(c4[39]), .sum(s5[22]), .carry(c5[22]));
full_adder s5fa26_1 (.a(s4[43]), .b(s4[44]), .cin(c4[41]), .sum(s5[23]), .carry(c5[23]));
full_adder s5fa27_1 (.a(s4[45]), .b(PP[15][12]), .cin(c4[43]), .sum(s5[24]), .carry(c5[24]));
full_adder s5fa28_1 (.a(PP[13][15]), .b(PP[14][14]), .cin(PP[15][13]), .sum(s5[25]), .carry(c5[25]));

// stage 6: Reduce to at most 2 bits per column
wire [27:0] s6, c6;

half_adder s6ha02_1 (.a(PP[0][2]), .b(PP[1][1]), .sum(s6[0]), .carry(c6[0]));
full_adder s6fa03_1 (.a(s5[0]), .b(PP[2][1]), .cin(PP[3][0]), .sum(s6[1]), .carry(c6[1]));
full_adder s6fa04_1 (.a(s5[1]), .b(PP[4][0]), .cin(c5[0]), .sum(s6[2]), .carry(c6[2]));
full_adder s6fa05_1 (.a(s5[2]), .b(c4[0]), .cin(c5[1]), .sum(s6[3]), .carry(c6[3]));
full_adder s6fa06_1 (.a(s5[3]), .b(c4[2]), .cin(c5[2]), .sum(s6[4]), .carry(c6[4]));
full_adder s6fa07_1 (.a(s5[4]), .b(c4[4]), .cin(c5[3]), .sum(s6[5]), .carry(c6[5]));
full_adder s6fa08_1 (.a(s5[5]), .b(c4[6]), .cin(c5[4]), .sum(s6[6]), .carry(c6[6]));
full_adder s6fa09_1 (.a(s5[6]), .b(c4[8]), .cin(c5[5]), .sum(s6[7]), .carry(c6[7]));
full_adder s6fa10_1 (.a(s5[7]), .b(c4[10]), .cin(c5[6]), .sum(s6[8]), .carry(c6[8]));
full_adder s6fa11_1 (.a(s5[8]), .b(c4[12]), .cin(c5[7]), .sum(s6[9]), .carry(c6[9]));
full_adder s6fa12_1 (.a(s5[9]), .b(c4[14]), .cin(c5[8]), .sum(s6[10]), .carry(c6[10]));
full_adder s6fa13_1 (.a(s5[10]), .b(c4[16]), .cin(c5[9]), .sum(s6[11]), .carry(c6[11]));
full_adder s6fa14_1 (.a(s5[11]), .b(c4[18]), .cin(c5[10]), .sum(s6[12]), .carry(c6[12]));
full_adder s6fa15_1 (.a(s5[12]), .b(c4[20]), .cin(c5[11]), .sum(s6[13]), .carry(c6[13]));
full_adder s6fa16_1 (.a(s5[13]), .b(c4[22]), .cin(c5[12]), .sum(s6[14]), .carry(c6[14]));
full_adder s6fa17_1 (.a(s5[14]), .b(c4[24]), .cin(c5[13]), .sum(s6[15]), .carry(c6[15]));
full_adder s6fa18_1 (.a(s5[15]), .b(c4[26]), .cin(c5[14]), .sum(s6[16]), .carry(c6[16]));
full_adder s6fa19_1 (.a(s5[16]), .b(c4[28]), .cin(c5[15]), .sum(s6[17]), .carry(c6[17]));
full_adder s6fa20_1 (.a(s5[17]), .b(c4[30]), .cin(c5[16]), .sum(s6[18]), .carry(c6[18]));
full_adder s6fa21_1 (.a(s5[18]), .b(c4[32]), .cin(c5[17]), .sum(s6[19]), .carry(c6[19]));
full_adder s6fa22_1 (.a(s5[19]), .b(c4[34]), .cin(c5[18]), .sum(s6[20]), .carry(c6[20]));
full_adder s6fa23_1 (.a(s5[20]), .b(c4[36]), .cin(c5[19]), .sum(s6[21]), .carry(c6[21]));
full_adder s6fa24_1 (.a(s5[21]), .b(c4[38]), .cin(c5[20]), .sum(s6[22]), .carry(c6[22]));
full_adder s6fa25_1 (.a(s5[22]), .b(c4[40]), .cin(c5[21]), .sum(s6[23]), .carry(c6[23]));
full_adder s6fa26_1 (.a(s5[23]), .b(c4[42]), .cin(c5[22]), .sum(s6[24]), .carry(c6[24]));
full_adder s6fa27_1 (.a(s5[24]), .b(c4[44]), .cin(c5[23]), .sum(s6[25]), .carry(c6[25]));
full_adder s6fa28_1 (.a(s5[25]), .b(c4[45]), .cin(c5[24]), .sum(s6[26]), .carry(c6[26]));
full_adder s6fa29_1 (.a(PP[14][15]), .b(PP[15][14]), .cin(c5[25]), .sum(s6[27]), .carry(c6[27]));

// Final Addition Stage using Brent-Kung Adder
wire [31:0] dm_a, dm_b, bk_sum;
wire final_cout;

assign dm_a[0] = PP[0][0];
assign dm_a[1] = PP[0][1];
assign dm_a[2] = s6[0];
assign dm_a[3] = s6[1];
assign dm_a[4] = s6[2];
assign dm_a[5] = s6[3];
assign dm_a[6] = s6[4];
assign dm_a[7] = s6[5];
assign dm_a[8] = s6[6];
assign dm_a[9] = s6[7];
assign dm_a[10] = s6[8];
assign dm_a[11] = s6[9];
assign dm_a[12] = s6[10];
assign dm_a[13] = s6[11];
assign dm_a[14] = s6[12];
assign dm_a[15] = s6[13];
assign dm_a[16] = s6[14];
assign dm_a[17] = s6[15];
assign dm_a[18] = s6[16];
assign dm_a[19] = s6[17];
assign dm_a[20] = s6[18];
assign dm_a[21] = s6[19];
assign dm_a[22] = s6[20];
assign dm_a[23] = s6[21];
assign dm_a[24] = s6[22];
assign dm_a[25] = s6[23];
assign dm_a[26] = s6[24];
assign dm_a[27] = s6[25];
assign dm_a[28] = s6[26];
assign dm_a[29] = s6[27];
assign dm_a[30] = PP[15][15];
assign dm_a[31] = 1'b0;

assign dm_b[0] = 1'b0;
assign dm_b[1] = PP[1][0];
assign dm_b[2] = PP[2][0];
assign dm_b[3] = c6[0];
assign dm_b[4] = c6[1];
assign dm_b[5] = c6[2];
assign dm_b[6] = c6[3];
assign dm_b[7] = c6[4];
assign dm_b[8] = c6[5];
assign dm_b[9] = c6[6];
assign dm_b[10] = c6[7];
assign dm_b[11] = c6[8];
assign dm_b[12] = c6[9];
assign dm_b[13] = c6[10];
assign dm_b[14] = c6[11];
assign dm_b[15] = c6[12];
assign dm_b[16] = c6[13];
assign dm_b[17] = c6[14];
assign dm_b[18] = c6[15];
assign dm_b[19] = c6[16];
assign dm_b[20] = c6[17];
assign dm_b[21] = c6[18];
assign dm_b[22] = c6[19];
assign dm_b[23] = c6[20];
assign dm_b[24] = c6[21];
assign dm_b[25] = c6[22];
assign dm_b[26] = c6[23];
assign dm_b[27] = c6[24];
assign dm_b[28] = c6[25];
assign dm_b[29] = c6[26];
assign dm_b[30] = c6[27];
assign dm_b[31] = 1'b0;

// Instantiate Brent-Kung Adder
bk_adder #(32) final_adder (
    .A(dm_a),
    .B(dm_b),
    .CIN(1'b0),
    .SUM(bk_sum),
    .COUT(final_cout)
);

assign product = result_sign ? (~bk_sum + 1) : bk_sum;

endmodule

module half_adder (
    input  a,
    input  b,
    output sum,
    output carry
);

assign sum   = a ^ b;
assign carry = a & b;

endmodule

module full_adder (
    input  a,
    input  b,
    input  cin,
    output sum,
    output carry
);

assign sum = a ^ b ^ cin;
assign carry = (a & b) | (b & cin) | (a & cin);

endmodule
