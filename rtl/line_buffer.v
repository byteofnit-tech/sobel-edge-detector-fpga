module line_buffer (
    clk,
    rst,
    in_valid,
    pixel_in,
    p00, p01, p02,
    p10, p11, p12,
    p20, p21, p22,
    out_valid
);
    parameter IMG_WIDTH = 160;

    input clk;
    input rst;
    input in_valid;
    input [7:0] pixel_in;
    output reg [7:0] p00, p01, p02;
    output reg [7:0] p10, p11, p12;
    output reg [7:0] p20, p21, p22;
    output reg out_valid;

    reg [7:0] lb0 [0:IMG_WIDTH-1];
    reg [7:0] lb1 [0:IMG_WIDTH-1];
    reg [15:0] col_ptr;
    reg [15:0] row_cnt;

    always @(posedge clk) begin
        if (rst) begin
            col_ptr <= 16'd0;
            row_cnt <= 16'd0;
            p00 <= 8'd0; p01 <= 8'd0; p02 <= 8'd0;
            p10 <= 8'd0; p11 <= 8'd0; p12 <= 8'd0;
            p20 <= 8'd0; p21 <= 8'd0; p22 <= 8'd0;
            out_valid <= 1'b0;
        end
        else if (in_valid) begin
            lb0[col_ptr] <= pixel_in;
            lb1[col_ptr] <= lb0[col_ptr];

            p00 <= p01;
            p01 <= p02;
            p02 <= lb1[col_ptr];

            p10 <= p11;
            p11 <= p12;
            p12 <= lb0[col_ptr];

            p20 <= p21;
            p21 <= p22;
            p22 <= pixel_in;

            if (row_cnt >= 16'd2 && col_ptr >= 16'd2)
                out_valid <= 1'b1;
            else
                out_valid <= 1'b0;

            if (col_ptr == IMG_WIDTH - 1) begin
                col_ptr <= 16'd0;
                row_cnt <= row_cnt + 16'd1;
            end
            else begin
                col_ptr <= col_ptr + 16'd1;
            end
        end
        else begin
            out_valid <= 1'b0;
        end
    end
endmodule