/*============================================================================
    Project: Trình điều khiển hiển thị đếm thời gian HDMI trên FPGA Gowin
    Module: clock_rtc (Real-Time Clock)
    Author: Luan Tran Nghieu
    Date: 28/09/2025
Description:
    Module này thực hiện chức năng của một đồng hồ thời gian thực (RTC).
Nó nhận một xung clock đầu vào (giả định là 50MHz) và tạo ra các
tín hiệu thời gian gồm giây, phút và giờ ở định dạng 24 giờ.
    Logic hoạt động:
    1. Một bộ đếm 26-bit (`counter`) được sử dụng để đếm số chu kỳ clock.
    2. Khi bộ đếm đạt đến 50,000,000 (tương đương 1 giây với clock 50MHz),
   nó sẽ tự reset và tăng giá trị của giây (`sec`) lên 1.
    3. Khi `sec` đạt 59, nó sẽ reset về 0 và tăng `min` lên 1.
    4. Khi `min` đạt 59, nó sẽ reset về 0 và tăng `hour` lên 1.
    5. Khi `hour` đạt 23, nó sẽ reset về 0.
    Tín hiệu `resetn` dùng để khởi tạo lại toàn bộ giá trị về 0.
//============================================================================*/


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
    // wire [7:0] count; // Đã vô hiệu hóa
    assign LED2 = 1'b0; // Gán giá trị mặc định cho LED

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

    /* // ================================
    // Đếm nút nhấn - ĐÃ VÔ HIỆU HÓA
    // ================================
    btn_counter u_btn_counter (
        .clk(clk_p),
        .resetn(sys_resetn),
        .btn1(btn1),
        .count(count)
    ); */

    // ================================
    // HDMI hiển thị thời gian
    // ================================
    svo_hdmi svo_hdmi_inst (
    .clk(clk_p),
    .resetn(sys_resetn),
    .clk_pixel(clk_p),
    .clk_5x_pixel(clk_p5),
    .locked(pll_lock),
    // .count(count), // Đã vô hiệu hóa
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