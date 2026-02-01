
module axi_bram_rw #(
    parameter C_M_AXI_ADDR_WIDTH = 15,
    parameter C_M_AXI_DATA_WIDTH = 32,
    parameter NUM_WORDS = 20,     // Number of 32-bit words to read
    parameter INPUT_WIDTH = 16,   // Width of each multiplier input
    parameter OUTPUT_WIDTH = 32   // Width of multiplier output
)(
    input wire M_AXI_ACLK,
    input wire M_AXI_ARESETN,

    // Master Interface Read Address Channel
    output reg [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_ARADDR,
    output wire [2:0] M_AXI_ARPROT,
    input  wire M_AXI_ARREADY,
    output reg M_AXI_ARVALID,

    // Master Interface Read Data Channel
    input  wire [C_M_AXI_DATA_WIDTH-1:0] M_AXI_RDATA,
    output reg M_AXI_RREADY,
    input  wire [1:0] M_AXI_RRESP,
    input  wire M_AXI_RVALID,

    // Master Interface Write Address Channel
    output reg [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_AWADDR,
    output wire [2:0] M_AXI_AWPROT,
    input  wire M_AXI_AWREADY,
    output reg M_AXI_AWVALID,

    // Master Interface Write Data Channel
    output reg [C_M_AXI_DATA_WIDTH-1:0] M_AXI_WDATA,
    input  wire M_AXI_WREADY,
    output wire [C_M_AXI_DATA_WIDTH/8-1:0] M_AXI_WSTRB,
    output reg M_AXI_WVALID,

    // Master Interface Write Response Channel
    output reg M_AXI_BREADY,
    input  wire [1:0] M_AXI_BRESP,
    input  wire M_AXI_BVALID,

    // User signals
    input wire [OUTPUT_WIDTH-1:0] mult_result,
    output reg process_done,
    output reg error_flag,
    output reg [INPUT_WIDTH-1:0] mult_a, mult_b,
    output reg [OUTPUT_WIDTH-1:0] result,
    output reg data_valid
);

// State machine states
localparam [3:0] IDLE         = 4'd0;
localparam [3:0] SEND_RADDR   = 4'd1;
localparam [3:0] WAIT_RVALID  = 4'd2;
localparam [3:0] COMPUTE      = 4'd3;
localparam [3:0] SEND_WRITE   = 4'd4;
localparam [3:0] CHECK_BSTAT  = 4'd5;
localparam [3:0] WAIT_BVALID  = 4'd6;
localparam [3:0] UPDATE_ADDR  = 4'd7;
localparam [3:0] DONE         = 4'd8;

reg [3:0] state;
reg [4:0] word_counter;
reg [C_M_AXI_ADDR_WIDTH-1:0] read_addr, write_addr;
reg [C_M_AXI_DATA_WIDTH-1:0] data_buffer;
// Tie off unused channels
assign M_AXI_AWPROT = 3'b000;
assign M_AXI_ARPROT = 3'b000;
assign M_AXI_WSTRB = {(C_M_AXI_DATA_WIDTH/8){1'b1}};

always @(posedge M_AXI_ACLK or negedge M_AXI_ARESETN) begin
    if (!M_AXI_ARESETN) begin
        state <= IDLE;
        M_AXI_ARADDR <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        M_AXI_AWADDR <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        M_AXI_WDATA <= {C_M_AXI_DATA_WIDTH{1'b0}};
        M_AXI_AWVALID <= 1'b0;
        M_AXI_ARVALID <= 1'b0;
        M_AXI_RREADY <= 1'b0;
        M_AXI_WVALID <= 1'b0;
        M_AXI_BREADY <= 1'b0;
        word_counter <= 5'd0;
        read_addr <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        write_addr <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        process_done <= 1'b0;
        error_flag <= 1'b0;
        mult_a <= {INPUT_WIDTH{1'b0}};
        mult_b <= {INPUT_WIDTH{1'b0}};
        result <= {OUTPUT_WIDTH{1'b0}};
        data_buffer <= {C_M_AXI_DATA_WIDTH{1'b0}};
        data_valid <= 1'b0;
    end
    else begin
        data_valid <= 1'b0;

        case (state)
            IDLE: begin
                // Initialize all counters and flags
                word_counter <= 5'd0;
                read_addr <= {C_M_AXI_ADDR_WIDTH{1'b0}};
                write_addr <= 15'h004C; // Starting write address
                error_flag <= 1'b0;
                M_AXI_ARVALID <= 1'b0;
                M_AXI_RREADY <= 1'b0;
                state <= SEND_RADDR;
            end

            SEND_RADDR: begin // Initiate address phase
                if (word_counter < NUM_WORDS) begin
                    M_AXI_ARADDR <= read_addr;
                    M_AXI_ARVALID <= 1'b1;
                    if (M_AXI_ARREADY && M_AXI_ARVALID) begin
                        state <= WAIT_RVALID;
                        M_AXI_ARVALID <= 1'b0;
                    end
                end
                else begin // All words read
                    state <= DONE;
                end
            end

            WAIT_RVALID: begin // Wait for slave to provide read data
                M_AXI_RREADY <= 1'b1;
                if (M_AXI_RREADY && M_AXI_RVALID) begin
                    data_buffer <= M_AXI_RDATA;
                    data_valid <= 1'b1;

                    // Check response for errors
                    if (M_AXI_RRESP != 2'b00) begin
                        error_flag <= 1'b1;
                    end

                    M_AXI_RREADY <= 1'b0;

                    state <= COMPUTE;
                end
            end

            COMPUTE: begin // Extract multiplier inputs from data_buffer
                mult_a <= data_buffer[31:16];
                mult_b <= data_buffer[15:0];
                state <= SEND_WRITE;
            end

            SEND_WRITE: begin // send write address
                M_AXI_AWADDR <= write_addr;
                M_AXI_WDATA <= mult_result;
                M_AXI_AWVALID <= 1'b1;
                M_AXI_WVALID <= 1'b1;
                result <= mult_result;
                if (M_AXI_AWVALID && M_AXI_WREADY) begin
                    state <= CHECK_BSTAT;
                    M_AXI_AWVALID <= 1'b0;
                end
            end

            CHECK_BSTAT: begin // receive bvalid and check response
                M_AXI_BREADY <= 1'b1;
                if (M_AXI_BREADY && M_AXI_BVALID) begin
                    // Check write response for errors
                    if (M_AXI_BRESP != 2'b00) begin
                        error_flag <= 1'b1;
                    end
                    M_AXI_AWVALID <= 1'b0;
                    M_AXI_WVALID <= 1'b0;
                    M_AXI_BREADY <= 1'b0;
                    state <= UPDATE_ADDR;
                end
            end

            UPDATE_ADDR: begin // update the address and counters
                word_counter <= word_counter + 1'b1;
                read_addr <= read_addr + 4;
                write_addr <= write_addr + 4;
                state <= SEND_RADDR;
            end

            DONE: begin // complete, Stay in DONE state
                M_AXI_ARVALID <= 1'b0;
                M_AXI_RREADY <= 1'b0;
                M_AXI_AWVALID <= 1'b0;
                M_AXI_WVALID <= 1'b0;
                M_AXI_BREADY <= 1'b0;
                process_done <= 1'b1;
            end

            default: state <= IDLE;
        endcase
    end
end

endmodule
