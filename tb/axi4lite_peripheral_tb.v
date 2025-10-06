module axi4lite_peripheral #
(
    parameter ADDR_WIDTH = 4,
    parameter DATA_WIDTH = 32
)
(
    input wire ACLK,
    input wire ARESETN,

    // Write address channel
    input wire [ADDR_WIDTH-1:0] S_AXI_AWADDR,
    input wire S_AXI_AWVALID,
    output reg S_AXI_AWREADY,

    // Write data channel
    input wire [DATA_WIDTH-1:0] S_AXI_WDATA,
    input wire [(DATA_WIDTH/8)-1:0] S_AXI_WSTRB,
    input wire S_AXI_WVALID,
    output reg S_AXI_WREADY,

    // Write response channel
    output reg [1:0] S_AXI_BRESP,
    output reg S_AXI_BVALID,
    input wire S_AXI_BREADY,

    // Read address channel
    input wire [ADDR_WIDTH-1:0] S_AXI_ARADDR,
    input wire S_AXI_ARVALID,
    output reg S_AXI_ARREADY,

    // Read data channel
    output reg [DATA_WIDTH-1:0] S_AXI_RDATA,
    output reg [1:0] S_AXI_RRESP,
    output reg S_AXI_RVALID,
    input wire S_AXI_RREADY
);

    // Internal registers
    reg [31:0] control_reg;
    reg [31:0] status_reg;
    reg [31:0] counter_reg;

    // AXI Write Logic
    always @(posedge ACLK) begin
        if (!ARESETN) begin
            S_AXI_AWREADY <= 0; S_AXI_WREADY <= 0; S_AXI_BVALID <= 0;
            control_reg <= 0; counter_reg <= 0;
        end else begin
            S_AXI_AWREADY <= ~S_AXI_AWREADY & S_AXI_AWVALID;
            S_AXI_WREADY  <= ~S_AXI_WREADY  & S_AXI_WVALID;

            // Write data
            if (S_AXI_AWREADY & S_AXI_WREADY & S_AXI_AWVALID & S_AXI_WVALID) begin
                case(S_AXI_AWADDR)
                    4'h0: control_reg <= S_AXI_WDATA;
                    4'h8: counter_reg <= S_AXI_WDATA;
                endcase
                S_AXI_BVALID <= 1;
                S_AXI_BRESP <= 2'b00;
            end else if (S_AXI_BVALID & S_AXI_BREADY)
                S_AXI_BVALID <= 0;
        end
    end

    // AXI Read Logic
    always @(posedge ACLK) begin
        if (!ARESETN) begin
            S_AXI_ARREADY <= 0; S_AXI_RVALID <= 0;
        end else begin
            S_AXI_ARREADY <= ~S_AXI_ARREADY & S_AXI_ARVALID;

            if (S_AXI_ARREADY & S_AXI_ARVALID & ~S_AXI_RVALID) begin
                case(S_AXI_ARADDR)
                    4'h0: S_AXI_RDATA <= control_reg;
                    4'h4: S_AXI_RDATA <= status_reg;
                    4'h8: S_AXI_RDATA <= counter_reg;
                    default: S_AXI_RDATA <= 32'hDEADBEEF;
                endcase
                S_AXI_RVALID <= 1;
                S_AXI_RRESP <= 2'b00;
            end else if (S_AXI_RVALID & S_AXI_RREADY)
                S_AXI_RVALID <= 0;
        end
    end

    // Counter logic
    always @(posedge ACLK) begin
        if (!ARESETN) counter_reg <= 0;
        else if (control_reg[0]) counter_reg <= counter_reg + 1;
    end

endmodule
