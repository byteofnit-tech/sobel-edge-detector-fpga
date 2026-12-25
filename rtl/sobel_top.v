module sobel_top (
    clk,
    rst,
    in_valid,
    pixel_in,
    pixel_out,
    out_valid
);
    parameter IMG_WIDTH = 160;
    parameter THRESHOLD = 12'd100;

    input clk;
    input rst;
    input in_valid;
    input [7:0] pixel_in;
    output [7:0] pixel_out;
    output out_valid;

    wire [7:0] w_p00, w_p01, w_p02;
    wire [7:0] w_p10, w_p11, w_p12;
    wire [7:0] w_p20, w_p21, w_p22;
    wire w_lb_valid;

    line_buffer #(
        .IMG_WIDTH(IMG_WIDTH)
    ) u_line_buffer (
        .clk(clk),
        .rst(rst),
        .in_valid(in_valid),
        .pixel_in(pixel_in),
        .p00(w_p00), .p01(w_p01), .p02(w_p02),
        .p10(w_p10), .p11(w_p11), .p12(w_p12),
        .p20(w_p20), .p21(w_p21), .p22(w_p22),
        .out_valid(w_lb_valid)
    );

    sobel_core #(
        .THRESHOLD(THRESHOLD)
    ) u_sobel_core (
        .clk(clk),
        .rst(rst),
        .in_valid(w_lb_valid),
        .p00(w_p00), .p01(w_p01), .p02(w_p02),
        .p10(w_p10), .p11(w_p11), .p12(w_p12),
        .p20(w_p20), .p21(w_p21), .p22(w_p22),
        .pixel_out(pixel_out),
        .out_valid(out_valid)
    );
endmodule