module sobel_core (
    clk,
    rst,
    in_valid,
    p00, p01, p02,
    p10, p11, p12,
    p20, p21, p22,
    pixel_out,
    out_valid
);
    parameter THRESHOLD = 12'd100;

    input clk;
    input rst;
    input in_valid;
    input [7:0] p00, p01, p02;
    input [7:0] p10, p11, p12;
    input [7:0] p20, p21, p22;
    output reg [7:0] pixel_out;
    output out_valid;

    reg [9:0] gx_pos, gx_neg;
    reg [9:0] gy_pos, gy_neg;
    reg signed [10:0] gx, gy;
    reg [11:0] mag;
    reg [3:0] valid_pipe;

    wire [10:0] abs_gx;
    wire [10:0] abs_gy;

    assign abs_gx = gx[10] ? (~gx + 11'd1) : gx;
    assign abs_gy = gy[10] ? (~gy + 11'd1) : gy;
    assign out_valid = valid_pipe[3];

    always @(posedge clk) begin
        if (rst) begin
            gx_pos <= 10'd0;
            gx_neg <= 10'd0;
            gy_pos <= 10'd0;
            gy_neg <= 10'd0;
            gx <= 11'sd0;
            gy <= 11'sd0;
            mag <= 12'd0;
            pixel_out <= 8'd0;
            valid_pipe <= 4'd0;
        end
        else begin
            gx_pos <= {2'b00, p02} + {1'b0, p12, 1'b0} + {2'b00, p22};
            gx_neg <= {2'b00, p00} + {1'b0, p10, 1'b0} + {2'b00, p20};
            gy_pos <= {2'b00, p20} + {1'b0, p21, 1'b0} + {2'b00, p22};
            gy_neg <= {2'b00, p00} + {1'b0, p01, 1'b0} + {2'b00, p02};

            gx <= $signed({1'b0, gx_pos}) - $signed({1'b0, gx_neg});
            gy <= $signed({1'b0, gy_pos}) - $signed({1'b0, gy_neg});

            mag <= {1'b0, abs_gx} + {1'b0, abs_gy};

            if (mag >= THRESHOLD)
                pixel_out <= 8'd255;
            else
                pixel_out <= 8'd0;

            valid_pipe <= {valid_pipe[2:0], in_valid};
        end
    end
endmodule