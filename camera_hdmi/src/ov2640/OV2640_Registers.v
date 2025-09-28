/**************************************************************************************************
 *
 * Module: OV2640_Registers
 * Description: Final, optimized configuration with maximum sharpness for VGA (640x480).
 *
 **************************************************************************************************/
module OV2640_Registers (
    input clk,
    input advance,
    input resend,
    output [15:0] command,
    output finished
);

    reg [9:0] address = 0;
    reg [15:0] command_reg = 0;
    reg finished_reg = 0;

    assign command = command_reg;
    assign finished = finished_reg;

    // --- Final Optimized Configuration for VGA (640x480) with Color Correction and MAX Sharpening ---
    reg [15:0] registers [511:0];

    initial begin
        // --- Software Reset ---
        registers[0]   = {8'hFF, 8'h01}; // Select Bank 1 (DSP)
        registers[1]   = {8'h12, 8'h80}; // Software reset
        
        // --- Base Configuration (Sensor Bank) ---
        registers[2]   = {8'hFF, 8'h00}; // Select Bank 0 (Sensor)
        registers[3]   = {8'h13, 8'hE0}; // COM4: Enable AEC/AWB/AGC
        registers[4]   = {8'h11, 8'h01}; // CLKRC: PCLK prescaler
        
        // --- Set Resolution to VGA (640x480) ---
        registers[5]   = {8'h12, 8'h00};
        registers[6]   = {8'h17, 8'h11};
        registers[7]   = {8'h18, 8'h61};
        registers[8]   = {8'h19, 8'h02};
        registers[9]   = {8'h1A, 8'h7A};
        registers[10]  = {8'h32, 8'h88};
        
        // --- Output Format (RGB565) ---
        registers[11]  = {8'h44, 8'h22}; // R_DVP_SP: Set DVP output to RGB565

        // --- Switch to DSP Bank for Image Processing ---
        registers[12]  = {8'hFF, 8'h01}; // Select Bank 1 (DSP)
        
        // --- Image Quality Enhancements ---
        // Saturation (Color Enhancement)
        registers[13]  = {8'h7D, 8'h08}; // Moderate-High Saturation
        
        // -- SHARPNESS CONTROL --
        // This is the key change to increase sharpness
        registers[14]  = {8'h92, 8'h0A}; // Edge enhancement factor (Increased from 0x04 to 0x0A)
        registers[15]  = {8'h93, 8'h88}; // Edge enhancement threshold
        
        // Gamma Curve
        registers[16]  = {8'h7A, 8'h20}; registers[17]  = {8'h7B, 8'h10};
        registers[18]  = {8'h7C, 8'h1E}; registers[19]  = {8'h7D, 8'h35};
        registers[20]  = {8'h7E, 8'h5A}; registers[21]  = {8'h7F, 8'h69};
        registers[22]  = {8'h80, 8'h76}; registers[23]  = {8'h81, 8'h80};
        registers[24]  = {8'h82, 8'h88}; registers[25]  = {8'h83, 8'h8F};
        registers[26]  = {8'h84, 8'h96}; registers[27]  = {8'h85, 8'hA3};
        registers[28]  = {8'h86, 8'hAF}; registers[29]  = {8'h87, 8'hC4};
        registers[30]  = {8'h88, 8'hD7}; registers[31]  = {8'h89, 8'hE8};

        // --- Return to Sensor Bank ---
        registers[32]  = {8'hFF, 8'h00}; // Select Bank 0 (Sensor)

        // --- End of Sequence ---
        registers[33]  = {16'hFFFF};
    end

    always @(posedge clk) begin
        if (resend) begin
            address <= 0;
            finished_reg <= 0;
            command_reg <= registers[0];
        end else if (advance && !finished_reg) begin
            address <= address + 1;
            command_reg <= registers[address + 1];
            if (registers[address + 1] == 16'hFFFF) begin
                finished_reg <= 1;
            end
        end
    end

endmodule