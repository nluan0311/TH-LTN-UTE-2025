/**************************************************************************************************
 *
 * Module: isp (Image Signal Processor) - RESOURCE OPTIMIZED VERSION
 * Description: Performs RAW to RGB conversion using a single line buffer stored in Block SRAM
 * to fit within the resource constraints of the GW1NSR-LV4C FPGA.
 *
 **************************************************************************************************/
module isp
#(
    parameter H_RES = 640,
    parameter V_RES = 480
)
(
    // Inputs
    input           I_pixclk,
    input           I_rst_n,
    input           I_href,
    input           I_vsync,
    input   [9:0]   I_raw_data,

    // Outputs
    output          O_de,
    output          O_vsync,
    output  [15:0]  O_rgb565
);

//=============================================================================
// Wires and Registers
//=============================================================================
reg [10:0]  h_cnt;
reg [9:0]   v_cnt;

reg         href_d1, href_d2, href_d3;
reg         vsync_d1, vsync_d2;

reg [9:0]   raw_d1, raw_d2; // Pixel pipeline registers

wire [9:0]  line_buffer_out; // Data read from B-SRAM

// Pixel window registers
reg [9:0]   p00, p01; // Previous line pixels
reg [9:0]   p10, p11; // Current line pixels

reg [4:0]   red;
reg [5:0]   green;
reg [4:0]   blue;

//=============================================================================
// Block SRAM instantiation for one Line Buffer
// This is the key optimization to reduce logic resource usage.
//=============================================================================
Gowin_pSRAM_Line_Buffer line_buffer_inst (
    .clk(I_pixclk),      // Write and Read clock
    .we(I_href),         // Write enable is active during href
    .addr(h_cnt),        // Address for both write and read
    .din(I_raw_data),    // Data to write into the buffer
    .dout(line_buffer_out) // Data read from the buffer
);

//=============================================================================
// Counters and Pipeline
//=============================================================================
always @(posedge I_pixclk or negedge I_rst_n) begin
    if (!I_rst_n) begin
        h_cnt <= 0;
        v_cnt <= 0;
        href_d1 <= 0;
        href_d2 <= 0;
        href_d3 <= 0;
        vsync_d1 <= 0;
        vsync_d2 <= 0;
    end else begin
        href_d1 <= I_href;
        href_d2 <= href_d1;
        href_d3 <= href_d2;
        vsync_d1 <= I_vsync;
        vsync_d2 <= vsync_d1;

        if (I_href) begin
            if (h_cnt == H_RES - 1)
                h_cnt <= 0;
            else
                h_cnt <= h_cnt + 1;
        end else begin
            h_cnt <= 0;
        end
        
        // V counter increments at the start of a new line
        if (href_d1 && !href_d2) begin
            if (v_cnt == V_RES - 1)
                v_cnt <= 0;
            else
                v_cnt <= v_cnt + 1;
        end
    end
end

// Create a small pipeline to align current pixel with pixel from previous line
always @(posedge I_pixclk) begin
    raw_d1 <= I_raw_data;
    raw_d2 <= raw_d1;
    
    // Build the 2x2 pixel processing window
    p00 <= line_buffer_out; // Pixel from previous line, previous column
    p01 <= line_buffer_out; // Pixel from previous line, current column
    p10 <= raw_d1;          // Pixel from current line, previous column
    p11 <= raw_d2;          // Pixel from current line, current column
end

//=============================================================================
// Simplified Demosaicing (Optimized for resources)
//=============================================================================
always @(posedge I_pixclk) begin
    if (!I_rst_n) begin
        red   <= 5'd0;
        green <= 6'd0;
        blue  <= 6'd0;
    end else if (href_d3) begin // Output is delayed by 3 cycles
        case ({v_cnt[0], h_cnt[0]}) // v_cnt and h_cnt are delayed due to pipeline
            // Location is Green pixel, in a R-G row
            2'b01: begin
                red   <= p10[9:5];
                green <= p11[9:4];
                blue  <= p01[9:5];
            end
            // Location is Red pixel, in a R-G row
            2'b00: begin
                red   <= p11[9:5];
                green <= (p10[9:4] + p01[9:4]) >> 1;
                blue  <= p00[9:5];
            end
            // Location is Blue pixel, in a G-B row
            2'b11: begin
                red   <= p01[9:5];
                green <= p11[9:4];
                blue  <= p10[9:5];
            end
            // Location is Green pixel, in a G-B row
            2'b10: begin
                red   <= p00[9:5];
                green <= p11[9:4];
                blue  <= p10[9:5];
            end
            default: begin
                red   <= 5'd0;
                green <= 6'd0;
                blue  <= 5'd0;
            end
        endcase
    end
end

//=============================================================================
// Output Assignment
//=============================================================================
assign O_de = href_d3;
assign O_vsync = vsync_d2;
assign O_rgb565 = {red, green, blue};

endmodule


// --- Gowin pSRAM Primitive for Line Buffer ---
// This sub-module describes a simple dual-port SRAM that the tool will
// synthesize into an efficient Block SRAM resource.
module Gowin_pSRAM_Line_Buffer (
    input clk,
    input we,
    input [10:0] addr, // Address width for 640 pixels (ceil(log2(640)) = 10) -> use 11 for safety
    input [9:0] din,
    output reg [9:0] dout
);
    // Infer a Block SRAM of depth 640 and width 10
    reg [9:0] mem [0:639];

    always @(posedge clk) begin
        if (we) begin
            mem[addr] <= din;
        end
        dout <= mem[addr]; // Read-first behavior
    end
endmodule