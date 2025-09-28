/**********************************************************************************
 *
 * Module: syn_gen
 * Description: Generates video synchronization and data enable signals.
 * Modified to center a smaller resolution image on a larger display.
 *
 **********************************************************************************/
module syn_gen
(
    input              I_pxl_clk   , // pixel clock
    input              I_rst_n     , // low active
    input      [15:0]  I_h_total   , // horizontal total time
    input      [15:0]  I_h_sync    , // horizontal sync time
    input      [15:0]  I_h_bporch  , // horizontal back porch
    input      [15:0]  I_h_res     , // horizontal resolution (Display)
    input      [15:0]  I_v_total   , // vertical total time
    input      [15:0]  I_v_sync    , // vertical sync time
    input      [15:0]  I_v_bporch  , // vertical back porch
    input      [15:0]  I_v_res     , // vertical resolution (Display)
    input      [15:0]  I_rd_hres   , // horizontal resolution (Read from memory)
    input      [15:0]  I_rd_vres   , // vertical resolution (Read from memory)
    input              I_hs_pol    , // HS polarity
    input              I_vs_pol    , // VS polarity
    output reg         O_rden      , // Read Enable
    output reg         O_de        , // Data Enable
    output reg         O_hs        ,
    output reg         O_vs
);

//====================================================
reg  [15:0]   V_cnt;
reg  [15:0]   H_cnt;

wire          Pout_de_w;
wire          Pout_hs_w;
wire          Pout_vs_w;
reg           Pout_de_dn;
reg           Pout_hs_dn;
reg           Pout_vs_dn;

wire          Rden_w;
reg           Rden_dn;

//==============================================================================
// --- START: Logic for Centering (FIXED) ---
// Calculate horizontal and vertical offsets to center the image.
// Use wires for calculation as inputs are not constants.
wire [15:0] H_OFFSET = (I_h_res - I_rd_hres) >> 1; // Division by 2
wire [15:0] V_OFFSET = (I_v_res - I_rd_vres) >> 1; // Division by 2
// --- END: Logic for Centering ---

//==============================================================================
//Generate HS, VS, DE signals
always@(posedge I_pxl_clk or negedge I_rst_n)
begin
    if(!I_rst_n)
        V_cnt <= 16'd0;
    else
        begin
            if((V_cnt >= (I_v_total-1'b1)) && (H_cnt >= (I_h_total-1'b1)))
                V_cnt <= 16'd0;
            else if(H_cnt >= (I_h_total-1'b1))
                V_cnt <=  V_cnt + 1'b1;
            else
                V_cnt <= V_cnt;
        end
end

//-------------------------------------------------------------
always @(posedge I_pxl_clk or negedge I_rst_n)
begin
    if(!I_rst_n)
        H_cnt <=  16'd0;
    else if(H_cnt >= (I_h_total-1'b1))
        H_cnt <=  16'd0 ;
    else
        H_cnt <=  H_cnt + 1'b1 ;
end

//-------------------------------------------------------------
// Pout_de_w defines the active display area for the entire screen (e.g., 1280x720)
assign  Pout_de_w = ((H_cnt>=(I_h_sync+I_h_bporch))&(H_cnt<=(I_h_sync+I_h_bporch+I_h_res-1'b1)))&
                    ((V_cnt>=(I_v_sync+I_v_bporch))&(V_cnt<=(I_v_sync+I_v_bporch+I_v_res-1'b1))) ;
assign  Pout_hs_w =  ~((H_cnt>=16'd0) & (H_cnt<=(I_h_sync-1'b1))) ;
assign  Pout_vs_w =  ~((V_cnt>=16'd0) & (V_cnt<=(I_v_sync-1'b1))) ;

//==============================================================================
// --- START: Modified Read Enable Logic ---
// Rden_w defines when to read data from the frame buffer.
// The active window is shifted by H_OFFSET and V_OFFSET to center it.
assign  Rden_w = ((H_cnt >= (I_h_sync + I_h_bporch + H_OFFSET)) & (H_cnt < (I_h_sync + I_h_bporch + H_OFFSET + I_rd_hres))) &
                 ((V_cnt >= (I_v_sync + I_v_bporch + V_OFFSET)) & (V_cnt < (I_v_sync + I_v_bporch + V_OFFSET + I_rd_vres)));
// --- END: Modified Read Enable Logic ---

//-------------------------------------------------------------
always@(posedge I_pxl_clk or negedge I_rst_n)
begin
    if(!I_rst_n)
        begin
            Pout_de_dn  <= 1'b0;
            Pout_hs_dn  <= 1'b1;
            Pout_vs_dn  <= 1'b1;
            Rden_dn     <= 1'b0;
        end
    else
        begin
            Pout_de_dn  <= Pout_de_w;
            Pout_hs_dn  <= Pout_hs_w;
            Pout_vs_dn  <= Pout_vs_w;
            Rden_dn     <= Rden_w;
        end
end

always@(posedge I_pxl_clk or negedge I_rst_n)
begin
    if(!I_rst_n)
        begin
            O_de  <= 1'b0;
            O_hs  <= 1'b1;
            O_vs  <= 1'b1;
            O_rden<= 1'b0;
        end
    else
        begin
            O_de  <= Pout_de_dn;
            O_hs  <= I_hs_pol ? ~Pout_hs_dn : Pout_hs_dn ;
            O_vs  <= I_vs_pol ? ~Pout_vs_dn : Pout_vs_dn ;
            O_rden<= Rden_dn;
        end
end

endmodule