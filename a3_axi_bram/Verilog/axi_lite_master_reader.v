module axi_lite_master_reader #(
    parameter C_M_AXI_ADDR_WIDTH = 15,
    parameter C_M_AXI_DATA_WIDTH = 32,
    parameter NUM_WORDS = 30      // Number of 32-bit words to read
)(
    input wire M_AXI_ACLK,
    input wire M_AXI_ARESETN,

    output wire [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_AWADDR,
    output wire [2:0] M_AXI_AWPROT,
    output wire M_AXI_AWVALID,
    input wire M_AXI_AWREADY,

    output wire [C_M_AXI_DATA_WIDTH-1:0] M_AXI_WDATA,
    output wire [C_M_AXI_DATA_WIDTH/8-1:0] M_AXI_WSTRB,
    output wire M_AXI_WVALID,
    input wire M_AXI_WREADY,

    input wire [1:0] M_AXI_BRESP,
    input wire M_AXI_BVALID,
    output wire M_AXI_BREADY,

    output reg [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_ARADDR,
    output wire [2:0] M_AXI_ARPROT,
    output reg M_AXI_ARVALID,
    input wire M_AXI_ARREADY,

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

// Tie off write channels (not used in this read-only master)
assign M_AXI_AWADDR = {C_M_AXI_ADDR_WIDTH{1'b0}};
assign M_AXI_AWPROT = 3'b000;
assign M_AXI_AWVALID = 1'b0;
assign M_AXI_WDATA = {C_M_AXI_DATA_WIDTH{1'b0}};
assign M_AXI_WSTRB = {(C_M_AXI_DATA_WIDTH/8){1'b0}};
assign M_AXI_WVALID = 1'b0;
assign M_AXI_BREADY = 1'b0;
assign M_AXI_ARPROT = 3'b000;

// FSM states (following working.v pattern)
localparam [1:0] IDLE         = 2'd0;
localparam [1:0] SEND_RADDR   = 2'd1;
localparam [1:0] WAIT_RVALID  = 2'd2;
localparam [1:0] DONE         = 2'd3;

reg [1:0] state;
reg [4:0] word_counter;
reg [C_M_AXI_ADDR_WIDTH-1:0] read_addr;

always @(posedge M_AXI_ACLK or negedge M_AXI_ARESETN) begin
    if (!M_AXI_ARESETN) begin
        state <= IDLE;
        M_AXI_ARADDR <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        M_AXI_ARVALID <= 1'b0;
        M_AXI_RREADY <= 1'b0;
        word_counter <= 32'd0;
        read_addr <= {C_M_AXI_ADDR_WIDTH{1'b0}};
        read_done <= 1'b0;
        read_count <= 32'd0;
        error_flag <= 1'b0;
        data_out <= {C_M_AXI_DATA_WIDTH{1'b0}};
        data_valid <= 1'b0;
    end
    else begin
        data_valid <= 1'b0;
        case (state)
            IDLE: begin
                // Initialize all counters and flags
                word_counter <= 5'd0;
                read_addr <= {C_M_AXI_ADDR_WIDTH{1'b0}};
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
                    data_out <= M_AXI_RDATA;
                    data_valid <= 1'b1;

                    // Check response for errors
                    if (M_AXI_RRESP != 2'b00) begin
                        error_flag <= 1'b1;
                    end

                    M_AXI_RREADY <= 1'b0;
                    read_addr <= read_addr + 4;
                    state <= SEND_RADDR;
                end
            end

            DONE: begin
                M_AXI_ARVALID <= 1'b0;
                M_AXI_RREADY <= 1'b0;
                read_done <= 1'b1;
            end
        endcase
    end
end

endmodule
