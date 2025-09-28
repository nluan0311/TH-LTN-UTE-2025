module font_rom (
    input  [4:0] char_code,     // Mã ký tự (0–17)
    input  [2:0] row,           // Dòng bitmap (0–7)
    output reg [7:0] bitmap     // 8-bit mỗi dòng ký tự
);
    always @(*) begin
        case (char_code)

            // ===== Digits 0–9 =====
            5'd0:  case (row)
                        0: bitmap = 8'b00111100;
                        1: bitmap = 8'b01000010;
                        2: bitmap = 8'b01000010;
                        3: bitmap = 8'b01000010;
                        4: bitmap = 8'b01000010;
                        5: bitmap = 8'b01000010;
                        6: bitmap = 8'b00111100;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd1:  case (row)
                        0: bitmap = 8'b00001000;
                        1: bitmap = 8'b00011000;
                        2: bitmap = 8'b00101000;
                        3: bitmap = 8'b00001000;
                        4: bitmap = 8'b00001000;
                        5: bitmap = 8'b00001000;
                        6: bitmap = 8'b00111110;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd2:  case (row)
                        0: bitmap = 8'b00111100;
                        1: bitmap = 8'b01000010;
                        2: bitmap = 8'b00000010;
                        3: bitmap = 8'b00001100;
                        4: bitmap = 8'b00110000;
                        5: bitmap = 8'b01000000;
                        6: bitmap = 8'b01111110;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd3:  case (row)
                        0: bitmap = 8'b00111100;
                        1: bitmap = 8'b01000010;
                        2: bitmap = 8'b00000010;
                        3: bitmap = 8'b00011100;
                        4: bitmap = 8'b00000010;
                        5: bitmap = 8'b01000010;
                        6: bitmap = 8'b00111100;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd4:  case (row)
                        0: bitmap = 8'b00000100;
                        1: bitmap = 8'b00001100;
                        2: bitmap = 8'b00010100;
                        3: bitmap = 8'b00100100;
                        4: bitmap = 8'b01111110;
                        5: bitmap = 8'b00000100;
                        6: bitmap = 8'b00000100;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd5:  case (row)
                        0: bitmap = 8'b01111110;
                        1: bitmap = 8'b01000000;
                        2: bitmap = 8'b01000000;
                        3: bitmap = 8'b01111100;
                        4: bitmap = 8'b00000010;
                        5: bitmap = 8'b01000010;
                        6: bitmap = 8'b00111100;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd6:  case (row)
                        0: bitmap = 8'b00111100;
                        1: bitmap = 8'b01000000;
                        2: bitmap = 8'b01000000;
                        3: bitmap = 8'b01111100;
                        4: bitmap = 8'b01000010;
                        5: bitmap = 8'b01000010;
                        6: bitmap = 8'b00111100;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd7:  case (row)
                        0: bitmap = 8'b01111110;
                        1: bitmap = 8'b00000010;
                        2: bitmap = 8'b00000100;
                        3: bitmap = 8'b00001000;
                        4: bitmap = 8'b00010000;
                        5: bitmap = 8'b00100000;
                        6: bitmap = 8'b01000000;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd8:  case (row)
                        0: bitmap = 8'b00111100;
                        1: bitmap = 8'b01000010;
                        2: bitmap = 8'b01000010;
                        3: bitmap = 8'b00111100;
                        4: bitmap = 8'b01000010;
                        5: bitmap = 8'b01000010;
                        6: bitmap = 8'b00111100;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd9:  case (row)
                        0: bitmap = 8'b00111100;
                        1: bitmap = 8'b01000010;
                        2: bitmap = 8'b01000010;
                        3: bitmap = 8'b00111110;
                        4: bitmap = 8'b00000010;
                        5: bitmap = 8'b00000010;
                        6: bitmap = 8'b00111100;
                    default: bitmap = 8'b00000000;
                   endcase

            // ===== Special Characters =====
            5'd10: case (row)
                        0: bitmap = 8'b00000000;
                        1: bitmap = 8'b00000000;
                        2: bitmap = 8'b00011000;
                        3: bitmap = 8'b00011000;
                        4: bitmap = 8'b00000000;
                        5: bitmap = 8'b00011000;
                        6: bitmap = 8'b00011000;
                    default: bitmap = 8'b00000000;
                   endcase  // :

            5'd11: case (row)
                        0: bitmap = 8'b00000000;
                        1: bitmap = 8'b01111110;
                        2: bitmap = 8'b00000000;
                        3: bitmap = 8'b01111110;
                        4: bitmap = 8'b00000000;
                        5: bitmap = 8'b00000000;
                        6: bitmap = 8'b00000000;
                    default: bitmap = 8'b00000000;
                   endcase  // =

            // ===== Letters for "COUNT" =====
            5'd12: case (row) // 'C'
                        0: bitmap = 8'b00111100;
                        1: bitmap = 8'b01000010;
                        2: bitmap = 8'b10000000;
                        3: bitmap = 8'b10000000;
                        4: bitmap = 8'b10000000;
                        5: bitmap = 8'b01000010;
                        6: bitmap = 8'b00111100;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd13: case (row) // 'O'
                        0: bitmap = 8'b00111100;
                        1: bitmap = 8'b01000010;
                        2: bitmap = 8'b10000001;
                        3: bitmap = 8'b10000001;
                        4: bitmap = 8'b10000001;
                        5: bitmap = 8'b01000010;
                        6: bitmap = 8'b00111100;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd14: case (row) // 'U'
                        0: bitmap = 8'b10000001;
                        1: bitmap = 8'b10000001;
                        2: bitmap = 8'b10000001;
                        3: bitmap = 8'b10000001;
                        4: bitmap = 8'b10000001;
                        5: bitmap = 8'b01000010;
                        6: bitmap = 8'b00111100;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd15: case (row) // 'N'
                        0: bitmap = 8'b10000001;
                        1: bitmap = 8'b11000001;
                        2: bitmap = 8'b10100001;
                        3: bitmap = 8'b10010001;
                        4: bitmap = 8'b10001001;
                        5: bitmap = 8'b10000101;
                        6: bitmap = 8'b10000011;
                    default: bitmap = 8'b00000000;
                   endcase

            5'd16: case (row) // 'T'
                        0: bitmap = 8'b11111111;
                        1: bitmap = 8'b00011000;
                        2: bitmap = 8'b00011000;
                        3: bitmap = 8'b00011000;
                        4: bitmap = 8'b00011000;
                        5: bitmap = 8'b00011000;
                        6: bitmap = 8'b00011000;
                    default: bitmap = 8'b00000000;
                   endcase

            // ===== Space =====
            5'd17: case (row)
                        0: bitmap = 8'b00000000;
                        1: bitmap = 8'b00000000;
                        2: bitmap = 8'b00000000;
                        3: bitmap = 8'b00000000;
                        4: bitmap = 8'b00000000;
                        5: bitmap = 8'b00000000;
                        6: bitmap = 8'b00000000;
                    default: bitmap = 8'b00000000;
                   endcase

            // ===== Fallback =====
            default: bitmap = 8'b00000000;
        endcase
    end
endmodule
