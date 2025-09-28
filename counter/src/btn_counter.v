/*

 *Author : Luan Tran Nghieu
 *file name: btn_counter.v
 

*/


module btn_counter(
    input clk,
    input resetn,
    input btn,
    output reg [7:0] count = 0
);
    reg btn_sync_0 = 0, btn_sync_1 = 0;
    reg btn_prev = 0;

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            btn_sync_0 <= 0;
            btn_sync_1 <= 0;
            btn_prev <= 0;
            count <= 0;
        end else begin
            // Chống dội nút
            btn_sync_0 <= btn;
            btn_sync_1 <= btn_sync_0;

            // Phát hiện sườn lên
            if (btn_sync_1 && !btn_prev)
                count <= count + 1;

            btn_prev <= btn_sync_1;
        end
    end
endmodule
