module clock_rtc (
    input clk,
    input resetn,
    output reg [5:0] sec,
    output reg [5:0] min,
    output reg [4:0] hour
);
    reg [25:0] counter;

    always @(posedge clk) begin
        if (!resetn) begin
            counter <= 0;
            sec <= 0;
            min <= 0;
            hour <= 5;
        end else begin
            counter <= counter + 1;
            if (counter == 50_000_000) begin
                counter <= 0;
                if (sec == 59) begin
                    sec <= 0;
                    if (min == 59) begin
                        min <= 0;
                        hour <= (hour == 23) ? 0 : hour + 1;
                    end else
                        min <= min + 1;
                end else
                    sec <= sec + 1;
            end
        end
    end
endmodule