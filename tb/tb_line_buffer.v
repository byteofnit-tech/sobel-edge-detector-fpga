`timescale 1ns / 1ps

module tb_line_buffer;
    reg clk;
    reg rst;
    reg in_valid;
    reg [7:0] pixel_in;
    wire [7:0] p00, p01, p02;
    wire [7:0] p10, p11, p12;
    wire [7:0] p20, p21, p22;
    wire out_valid;

    integer i;
    integer win_cnt;
    integer err_count;

    line_buffer #(
        .IMG_WIDTH(4)
    ) dut (
        .clk(clk),
        .rst(rst),
        .in_valid(in_valid),
        .pixel_in(pixel_in),
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .out_valid(out_valid)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst = 1'b1;
        in_valid = 1'b0;
        pixel_in = 8'd0;
        win_cnt = 0;
        err_count = 0;

        #20;
        @(negedge clk);
        rst = 1'b0;

        for (i = 0; i < 12; i = i + 1) begin
            in_valid = 1'b1;
            pixel_in = i;
            @(negedge clk);
        end

        in_valid = 1'b0;
        #40;

        if (err_count == 0 && win_cnt == 2)
            $display("ALL LINE BUFFER TESTS PASSED WITH 0 ERRORS");
        else
            $display("TEST FAILED: %0d errors, %0d windows checked", err_count, win_cnt);
        $finish;
    end

    always @(negedge clk) begin
        if (out_valid) begin
            if (win_cnt == 0) begin
                if (p00 !== 8'd0 || p01 !== 8'd1 || p02 !== 8'd2 ||
                    p10 !== 8'd4 || p11 !== 8'd5 || p12 !== 8'd6 ||
                    p20 !== 8'd8 || p21 !== 8'd9 || p22 !== 8'd10) begin
                    $display("MISMATCH at Window 0");
                    err_count = err_count + 1;
                end
                else
                    $display("PASS Window 0: [0,1,2 | 4,5,6 | 8,9,10]");
            end
            else if (win_cnt == 1) begin
                if (p00 !== 8'd1 || p01 !== 8'd2 || p02 !== 8'd3 ||
                    p10 !== 8'd5 || p11 !== 8'd6 || p12 !== 8'd7 ||
                    p20 !== 8'd9 || p21 !== 8'd10 || p22 !== 8'd11) begin
                    $display("MISMATCH at Window 1");
                    err_count = err_count + 1;
                end
                else
                    $display("PASS Window 1: [1,2,3 | 5,6,7 | 9,10,11]");
            end
            win_cnt = win_cnt + 1;
        end
    end
endmodule