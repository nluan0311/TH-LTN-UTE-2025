/*

 *Author : Luan Tran Nghieu
 *file name: top.v
 

*/
module btn_counter (
    input clk,
    input resetn,
    input btn1,  // NHẤN = 0, THẢ = 1 → active low
    output reg [9:0] count = 0  // 0–999
);
    // ==== Đồng bộ nút bấm ====
    reg btn_sync_0 = 0, btn_sync_1 = 0;
    wire btn_debounced = btn_sync_1;

    // ==== Bộ lọc chống dội ====
    reg [19:0] debounce_cnt = 0;
    reg btn_stable = 0;
    reg btn_stable_prev = 0;

    // ==== Giữ nút ====
    reg [25:0] hold_counter = 0;
    reg [25:0] repeat_counter = 0;

    localparam DEBOUNCE_DELAY = 20_000;         // ~0.4ms @ 50MHz
    localparam HOLD_TIME      = 26'd50_000_000; // 1s để bắt đầu auto
    localparam REPEAT_TIME    = 26'd50_000_000; // 1s giữa mỗi lần auto tăng

    // ==== Đồng bộ và debounce ====
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            btn_sync_0 <= 0;
            btn_sync_1 <= 0;
            debounce_cnt <= 0;
            btn_stable <= 0;
            btn_stable_prev <= 0;
        end else begin
            btn_sync_0 <= ~btn1;       // Active low -> đảo
            btn_sync_1 <= btn_sync_0;

            // Debounce
            if (btn_sync_1 == btn_stable)
                debounce_cnt <= 0;
            else if (debounce_cnt < DEBOUNCE_DELAY)
                debounce_cnt <= debounce_cnt + 1;
            else begin
                debounce_cnt <= 0;
                btn_stable <= btn_sync_1;
            end

            btn_stable_prev <= btn_stable;
        end
    end

    // ==== Đếm số ====
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            count <= 0;
            hold_counter <= 0;
            repeat_counter <= 0;
        end else begin
            if (btn_stable) begin
                if (!btn_stable_prev) begin
                    // Nhấn lần đầu (rising edge sau debounce)
                    if (count < 999)
                        count <= count + 1;
                    hold_counter <= 0;
                    repeat_counter <= 0;
                end else if (hold_counter >= HOLD_TIME) begin
                    // Giữ lâu → tăng liên tục mỗi 1s
                    if (repeat_counter >= REPEAT_TIME) begin
                        repeat_counter <= 0;
                        if (count < 999)
                            count <= count + 1;
                    end else begin
                        repeat_counter <= repeat_counter + 1;
                    end
                end else begin
                    hold_counter <= hold_counter + 1;
                    repeat_counter <= 0;
                end
            end else begin
                hold_counter <= 0;
                repeat_counter <= 0;
            end
        end
    end
endmodule

//Module top
module top(
    input clk,
    input resetn,
    input btn1, 
   
    output       tmds_clk_n,
    output       tmds_clk_p,
    output [2:0] tmds_d_n,
    output [2:0] tmds_d_p,
    output LED2

);

    wire clk_p, clk_p5, pll_lock;
    wire sys_resetn;
    wire [7:0] count;
    assign LED2 = count;

    // ================================
    // PLL tạo xung 5x pixel
    // ================================
    Gowin_PLLVR Gowin_PLLVR_inst (
        .clkout(clk_p5),
        .lock(pll_lock),
        .clkin(clk)
    );

    // ================================
    // Chia xung 5x xuống pixel (x5)
    // ================================
    Gowin_CLKDIV u_div_5 (
        .clkout(clk_p),
        .hclkin(clk_p5),
        .resetn(pll_lock)
    );

    // ================================
    // Đồng bộ reset
    // ================================
    Reset_Sync u_Reset_Sync (
        .clk(clk_p),
        .ext_reset(resetn & pll_lock),
        .resetn(sys_resetn)
    );

    // ================================
    // Đếm nút nhấn
    // ================================
    btn_counter u_btn_counter (
        .clk(clk_p),
        .resetn(sys_resetn),
        .btn1(btn1),
        .count(count)
    );

    // ================================
    // HDMI hiển thị đếm và thời gian
    // ================================
    svo_hdmi svo_hdmi_inst (
    .clk(clk_p),
    .resetn(sys_resetn),
    .clk_pixel(clk_p),
    .clk_5x_pixel(clk_p5),
    .locked(pll_lock),
    .count(count),
    .tmds_clk_n(tmds_clk_n),
    .tmds_clk_p(tmds_clk_p),
    .tmds_d_n(tmds_d_n),
    .tmds_d_p(tmds_d_p)
    );

endmodule
// ==============================
// Đồng bộ tín hiệu reset
// ==============================
module Reset_Sync (
 input clk,
 input ext_reset,
 output resetn
);

 reg [3:0] reset_cnt = 0;
 
 always @(posedge clk or negedge ext_reset) begin
     if (~ext_reset)
         reset_cnt <= 4'b0;
     else
         reset_cnt <= reset_cnt + !resetn;
 end
 
 assign resetn = &reset_cnt;

endmodule