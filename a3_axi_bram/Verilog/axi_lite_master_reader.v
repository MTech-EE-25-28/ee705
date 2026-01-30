
module axi_lite_master_reader #(
    parameter C_M_AXI_ADDR_WIDTH = 15,
    parameter C_M_AXI_DATA_WIDTH = 32,
    parameter NUM_WORDS = 16      // Number of 32-bit words to read
)(
    input wire M_AXI_ACLK,
    input wire M_AXI_ARESETN,

    // Master Interface Write Address Channel
    output wire [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_AWADDR,
    output wire [2:0] M_AXI_AWPROT,
    output wire M_AXI_AWVALID,
    input wire M_AXI_AWREADY,

    // Master Interface Write Data Channel
    output wire [C_M_AXI_DATA_WIDTH-1:0] M_AXI_WDATA,
    output wire [C_M_AXI_DATA_WIDTH/8-1:0] M_AXI_WSTRB,
    output wire M_AXI_WVALID,
    input wire M_AXI_WREADY,

    // Master Interface Write Response Channel
    input wire [1:0] M_AXI_BRESP,
    input wire M_AXI_BVALID,
    output wire M_AXI_BREADY,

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
    output reg read_done,
    output reg [31:0] read_count,
    output reg error_flag,
    output reg [C_M_AXI_DATA_WIDTH-1:0] data_out,
    output reg data_valid
);

// State machine states
localparam IDLE = 3'd0;
localparam SEND_ADDR = 3'd1;
localparam WAIT_DATA = 3'd2;
localparam READ_DATA = 3'd3;
localparam DONE = 3'd4;

reg [2:0] state;
reg [4:0] word_counter;
reg [C_M_AXI_ADDR_WIDTH-1:0] current_addr;

// Tie off write channels (not used)
assign M_AXI_AWADDR = {C_M_AXI_ADDR_WIDTH{1'b0}};
assign M_AXI_AWPROT = 3'b000;
assign M_AXI_AWVALID = 1'b0;
assign M_AXI_WDATA = {C_M_AXI_DATA_WIDTH{1'b0}};
assign M_AXI_WSTRB = {(C_M_AXI_DATA_WIDTH/8){1'b0}};
assign M_AXI_WVALID = 1'b0;
assign M_AXI_BREADY = 1'b0;

// Read protection type
assign M_AXI_ARPROT = 3'b000;

// State machine for reading all memory locations
always @(posedge M_AXI_ACLK) begin
    if (!M_AXI_ARESETN) begin
        state <= IDLE;
        M_AXI_ARADDR <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        M_AXI_ARVALID <= 1'b0;
        M_AXI_RREADY <= 1'b0;
        word_counter <= 32'd0;
        current_addr <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        read_done <= 1'b0;
        read_count <= 32'd0;
        error_flag <= 1'b0;
        data_out <= {C_M_AXI_DATA_WIDTH{1'b0}};
        data_valid <= 1'b0;
    end
    else begin
        data_valid <= 1'b0; // Default, pulse for one cycle when data is valid
        case (state)
            IDLE: begin
                read_done <= 1'b0;
                word_counter <= 4'd0;
                current_addr <= {C_M_AXI_ADDR_WIDTH{1'b0}};
                read_count <= 32'd0;
                error_flag <= 1'b0;
                state <= SEND_ADDR;
            end

            SEND_ADDR: begin
                if (word_counter < NUM_WORDS) begin
                    M_AXI_ARADDR <= current_addr;
                    M_AXI_ARVALID <= 1'b1;
                    M_AXI_RREADY <= 1'b1;
                    state <= WAIT_DATA;
                end
                else begin
                    state <= DONE;
                end
            end

            WAIT_DATA: begin
                if (M_AXI_ARREADY && M_AXI_ARVALID) begin
                    M_AXI_ARVALID <= 1'b0;
                    state <= READ_DATA;
                end
            end

            READ_DATA: begin
                if (M_AXI_RVALID && M_AXI_RREADY) begin
                    // Capture read data
                    data_out <= M_AXI_RDATA;
                    data_valid <= 1'b1;

                    // Check for errors
                    if (M_AXI_RRESP != 2'b00) begin
                        error_flag <= 1'b1;
                    end

                    // Increment counters
                    word_counter <= word_counter + 1'b1;
                    read_count <= read_count + 1'b1;
                    current_addr <= current_addr + 4; // Increment by 4 for byte addressing (AXI standard)

                    M_AXI_RREADY <= 1'b0;
                    state <= SEND_ADDR;
                end
            end

            DONE: begin
                read_done <= 1'b1;
                M_AXI_ARVALID <= 1'b0;
                M_AXI_RREADY <= 1'b0;
                // Stay in DONE state
            end

            default: begin
                state <= IDLE;
            end
        endcase
    end
end

endmodule
