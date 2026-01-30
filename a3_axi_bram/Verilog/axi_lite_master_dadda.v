
module axi_lite_master_dadda #(
    parameter C_M_AXI_ADDR_WIDTH = 15,
    parameter C_M_AXI_DATA_WIDTH = 32,
    parameter NUM_WORDS = 16,     // Number of 32-bit words to read
    parameter INPUT_WIDTH = 16,   // Width of each multiplier input
    parameter OUTPUT_WIDTH = 32   // Width of multiplier output
)(
    input wire M_AXI_ACLK,
    input wire M_AXI_ARESETN,

    // Master Interface Write Address Channel
    output reg [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_AWADDR,
    output wire [2:0] M_AXI_AWPROT,
    output reg M_AXI_AWVALID,
    input wire M_AXI_AWREADY,

    // Master Interface Write Data Channel
    output reg [C_M_AXI_DATA_WIDTH-1:0] M_AXI_WDATA,
    output reg [C_M_AXI_DATA_WIDTH/8-1:0] M_AXI_WSTRB,
    output reg M_AXI_WVALID,
    input wire M_AXI_WREADY,

    // Master Interface Write Response Channel
    input wire [1:0] M_AXI_BRESP,
    input wire M_AXI_BVALID,
    output reg M_AXI_BREADY,

    // Master Interface Read Address Channel
    output reg [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_ARADDR,
    output wire [2:0] M_AXI_ARPROT,
    output reg M_AXI_ARVALID,
    input wire M_AXI_ARREADY,

    // Master Interface Read Data Channel
    input wire [C_M_AXI_DATA_WIDTH-1:0] M_AXI_RDATA,
    input wire [1:0] M_AXI_RRESP,
    input wire M_AXI_RVALID,
    output reg M_AXI_RREADY,

    // User signals
    output reg process_done,
    output reg [31:0] operation_count,
    output reg error_flag
);

// State machine states
localparam IDLE = 4'd0;
localparam READ_ADDR = 4'd1;
localparam WAIT_READ = 4'd2;
localparam GET_DATA = 4'd3;
localparam COMPUTE = 4'd4;
localparam WRITE_ADDR = 4'd5;
localparam WRITE_DATA = 4'd6;
localparam WAIT_WRITE_RESP = 4'd7;
localparam DONE = 4'd8;

reg [3:0] state;
reg [4:0] word_counter;
reg [C_M_AXI_ADDR_WIDTH-1:0] read_addr;
reg [C_M_AXI_ADDR_WIDTH-1:0] write_addr;
reg [C_M_AXI_ADDR_WIDTH-1:0] write_base_addr;

// Dadda multiplier signals
reg [INPUT_WIDTH-1:0] mult_a;
reg [INPUT_WIDTH-1:0] mult_b;
wire [OUTPUT_WIDTH-1:0] mult_result;
reg mult_valid;

// Instantiate Dadda Multiplier
dadda_multiplier #(
    .WIDTH(INPUT_WIDTH)
) dadda_mult_inst (
    .a(mult_a),
    .b(mult_b),
    .product(mult_result)
);

// Write protection and strobe
assign M_AXI_AWPROT = 3'b000;
assign M_AXI_ARPROT = 3'b000;

// State machine for reading, computing, and writing back
always @(posedge M_AXI_ACLK) begin
    if (!M_AXI_ARESETN) begin
        state <= IDLE;
        M_AXI_ARADDR <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        M_AXI_ARVALID <= 1'b0;
        M_AXI_RREADY <= 1'b0;
        M_AXI_AWADDR <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        M_AXI_AWVALID <= 1'b0;
        M_AXI_WDATA <= {C_M_AXI_DATA_WIDTH{1'b0}};
        M_AXI_WSTRB <= {(C_M_AXI_DATA_WIDTH/8){1'b0}};
        M_AXI_WVALID <= 1'b0;
        M_AXI_BREADY <= 1'b0;
        word_counter <= 5'd0;
        read_addr <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        write_addr <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        write_base_addr <= 15'h1000; // Write results starting at 0x1000
        process_done <= 1'b0;
        operation_count <= 32'd0;
        error_flag <= 1'b0;
        mult_a <= {INPUT_WIDTH{1'b0}};
        mult_b <= {INPUT_WIDTH{1'b0}};
        mult_valid <= 1'b0;
    end
    else begin
        case (state)
            IDLE: begin
                process_done <= 1'b0;
                word_counter <= 5'd0;
                read_addr <= {C_M_AXI_ADDR_WIDTH{1'b0}};
                write_addr <= write_base_addr;
                operation_count <= 32'd0;
                error_flag <= 1'b0;
                mult_valid <= 1'b0;
                state <= READ_ADDR;
            end

            READ_ADDR: begin
                if (word_counter < NUM_WORDS) begin
                    M_AXI_ARADDR <= read_addr;
                    M_AXI_ARVALID <= 1'b1;
                    M_AXI_RREADY <= 1'b1;
                    state <= WAIT_READ;
                end
                else begin
                    state <= DONE;
                end
            end

            WAIT_READ: begin
                if (M_AXI_ARREADY && M_AXI_ARVALID) begin
                    M_AXI_ARVALID <= 1'b0;
                    state <= GET_DATA;
                end
            end

            GET_DATA: begin
                if (M_AXI_RVALID && M_AXI_RREADY) begin
                    // Extract two 16-bit values from 32-bit read data
                    mult_a <= M_AXI_RDATA[15:0];   // Lower 16 bits
                    mult_b <= M_AXI_RDATA[31:16];  // Upper 16 bits
                    mult_valid <= 1'b1;

                    // Check for read errors
                    if (M_AXI_RRESP != 2'b00) begin
                        error_flag <= 1'b1;
                    end

                    M_AXI_RREADY <= 1'b0;
                    state <= COMPUTE;
                end
            end

            COMPUTE: begin
                // Wait one cycle for multiplier to compute (combinational)
                mult_valid <= 1'b0;
                state <= WRITE_ADDR;
            end

            WRITE_ADDR: begin
                // Send write address
                M_AXI_AWADDR <= write_addr;
                M_AXI_AWVALID <= 1'b1;

                // Prepare write data
                M_AXI_WDATA <= mult_result;
                M_AXI_WSTRB <= 4'b1111; // Write all bytes
                M_AXI_WVALID <= 1'b1;
                M_AXI_BREADY <= 1'b1;

                state <= WRITE_DATA;
            end

            WRITE_DATA: begin
                // Wait for address and data handshakes
                if (M_AXI_AWREADY && M_AXI_AWVALID) begin
                    M_AXI_AWVALID <= 1'b0;
                end

                if (M_AXI_WREADY && M_AXI_WVALID) begin
                    M_AXI_WVALID <= 1'b0;
                end

                // Move to response state when both handshakes complete
                if ((M_AXI_AWREADY || !M_AXI_AWVALID) &&
                    (M_AXI_WREADY || !M_AXI_WVALID)) begin
                    state <= WAIT_WRITE_RESP;
                end
            end

            WAIT_WRITE_RESP: begin
                if (M_AXI_BVALID && M_AXI_BREADY) begin
                    M_AXI_BREADY <= 1'b0;

                    // Check for write errors
                    if (M_AXI_BRESP != 2'b00) begin
                        error_flag <= 1'b1;
                    end

                    // Increment counters
                    word_counter <= word_counter + 1'b1;
                    operation_count <= operation_count + 1'b1;
                    read_addr <= read_addr + 4;   // Next input (byte addressing)
                    write_addr <= write_addr + 4;  // Next output location

                    state <= READ_ADDR;
                end
            end

            DONE: begin
                process_done <= 1'b1;
                M_AXI_ARVALID <= 1'b0;
                M_AXI_RREADY <= 1'b0;
                M_AXI_AWVALID <= 1'b0;
                M_AXI_WVALID <= 1'b0;
                M_AXI_BREADY <= 1'b0;
                // Stay in DONE state
            end

            default: begin
                state <= IDLE;
            end
        endcase
    end
end

endmodule
