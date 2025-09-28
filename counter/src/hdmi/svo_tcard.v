`timescale 1ns / 1ps
`include "svo_defines.vh"

module svo_tcard #( `SVO_DEFAULT_PARAMS ) (
    input clk, resetn,
    input [31:0] count,
    output reg out_axis_tvalid,
    input out_axis_tready,
    output reg [SVO_BITS_PER_PIXEL-1:0] out_axis_tdata,
    output reg [0:0] out_axis_tuser
);
    `SVO_DECLS

//     ==========================
//     Clock RTC
//     ==========================
//    wire [5:0] sec, min;
//    wire [4:0] hour;

//    clock_rtc rtc_inst (
//        .clk(clk),
//        .resetn(resetn),
//        .sec(sec),
//        .min(min),
//        .hour(hour)
//    );

    // ==========================
    // Font ROM
    // ==========================
    reg [4:0] char_code;
    reg [2:0] font_row;
    wire [7:0] bitmap;

    font_rom font_inst (
        .char_code(char_code),
        .row(font_row),
        .bitmap(bitmap)
    );

    // ==========================
    // Display constants
    // ==========================
    localparam FONT_SCALE   = 2;
    //localparam CHAR_WIDTH  = 8 * FONT_SCALE;
    localparam CHAR_WIDTH   = 8 * FONT_SCALE;
  //  localparam CHAR_WIDTH_2   = 12 * FONT_SCALE; //luuy
    localparam CHAR_HEIGHT  = 8 * FONT_SCALE;
//    localparam TEXT_WIDTH1  = CHAR_WIDTH * 8;   // hh:mm:ss
    localparam TEXT_WIDTH2  = CHAR_WIDTH * 11;  // Count = XX
    localparam TEXT_HEIGHT  = CHAR_HEIGHT;

    //Tọa độ
//    localparam TEXT_X1 = (SVO_HOR_PIXELS - TEXT_WIDTH1) / 2;
    localparam TEXT_X2 = (SVO_HOR_PIXELS - TEXT_WIDTH2) / 2;

//    localparam TEXT_Y_1 = (SVO_VER_PIXELS / 2) - CHAR_HEIGHT - 4;
    localparam TEXT_Y_2 = (SVO_VER_PIXELS / 2) ;
//   localparam TEXT_Y_2 = (SVO_VER_PIXELS / 2) + 4;

    // ==========================
    // Render text
    // ==========================
    reg [4:0] line1[0:7];
    reg [4:0] line2[0:11];

    always @(*) begin
//        line1[0] = (hour / 10) % 10;
//        line1[1] = hour % 10;
//        line1[2] = 5'd10; // ':'
//        line1[3] = (min / 10) % 10;
//        line1[4] = min % 10;
//        line1[5] = 5'd10; // ':'
//        line1[6] = (sec / 10) % 10;
//        line1[7] = sec % 10;

        line2[0]  = 5'd12; // 'C'
        line2[1]  = 5'd13; // 'O'
        line2[2]  = 5'd14; // 'U'
        line2[3]  = 5'd15; // 'N'
        line2[4]  = 5'd16; // 'T'
        line2[5]  = 5'd17; // ' '
        line2[6]  = 5'd11; // '='
        line2[7]  = 5'd17; // ' '
        line2[8]  = (count / 100);
        line2[9]  = ((count / 10) % 10);
        line2[10] = (count % 10);
        line2[11] = 5'd17; // ' ' COUNT = 00 
    end

    // ==========================
    // Cursor & scan logic
    // ==========================
    reg [`SVO_XYBITS-1:0] hcursor, vcursor;
    reg [7:0] r, g, b;
    reg first_pixel_flag;

//    wire in_line1_area = (hcursor >= TEXT_X1 && hcursor < TEXT_X1 + TEXT_WIDTH1 &&
//                          vcursor >= TEXT_Y_1 && vcursor < TEXT_Y_1 + TEXT_HEIGHT);
    wire [10:0] rel_x = in_line2_area ? (hcursor - TEXT_X2) : 0;
    wire [6:0] rel_y = in_line2_area ? (vcursor - TEXT_Y_2) : 0;
    wire in_line2_area = (hcursor >= TEXT_X2 && hcursor < TEXT_X2 + TEXT_WIDTH2 &&
                          vcursor >= TEXT_Y_2 && vcursor < TEXT_Y_2 + TEXT_HEIGHT);
    wire [10:0] rel_x = in_line1_area ? (hcursor - TEXT_X1) :
                       in_line2_area ? (hcursor - TEXT_X2) : 0;
    wire [6:0] rel_y = in_line1_area ? (vcursor - TEXT_Y_1) :
                       in_line2_area ? (vcursor - TEXT_Y_2) : 0;

    wire [3:0] char_idx  = rel_x / CHAR_WIDTH;
    wire [3:0] pixel_idx = (rel_x / FONT_SCALE) % 8;
    wire [3:0] font_y    = rel_y / FONT_SCALE;

    always @(*) begin
//    if (in_line1_area && char_idx < 8)
//        char_code = line1[char_idx];
    if (in_line2_area && char_idx < 12)
        char_code = line2[char_idx];
    else
        char_code = 0;

    font_row = font_y;
end


    wire font_pixel = bitmap[7 - pixel_idx];

    // ==========================
    // AXI-Stream pixel generator
    // ==========================
    always @(posedge clk) begin
        if (!resetn) begin
            hcursor <= 0;
            vcursor <= 0;
            out_axis_tvalid <= 0;
            out_axis_tdata <= 0;
            out_axis_tuser <= 0;
            first_pixel_flag <= 1;
        end else if (!out_axis_tvalid || out_axis_tready) begin
            // --- Set pixel color ---
//            if (in_line1_area && font_pixel)
//                {r, g, b} <= {8'hFF, 8'h00, 8'h00};  // Red
            if (in_line2_area && font_pixel)
                {r, g, b} <= {8'h00, 8'h00, 8'h00};  // Black
            else
                {r, g, b} <= {8'hFF, 8'hFF, 8'hFF};  // White background

            // --- Set AXI-Stream signals ---
            out_axis_tvalid    <= 1;
            out_axis_tdata     <= {b[SVO_BITS_PER_BLUE-1:0],
                                   g[SVO_BITS_PER_GREEN-1:0],
                                   r[SVO_BITS_PER_RED-1:0]};
            out_axis_tuser[0]  <= first_pixel_flag;

            first_pixel_flag   <= 0;

            // --- Move cursor ---
            if (hcursor == SVO_HOR_PIXELS - 1) begin
                hcursor <= 0;
                if (vcursor == SVO_VER_PIXELS - 1) begin
                    vcursor <= 0;
                    first_pixel_flag <= 1;  // Set tuser for next frame
                end else begin
                    vcursor <= vcursor + 1;
                end
            end else begin
                hcursor <= hcursor + 1;
            end
        end
    end
endmodule