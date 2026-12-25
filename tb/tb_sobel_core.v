`timescale 1ns / 1ps

module tb_sobel_core;
    reg clk;
    reg rst;
    reg in_valid;
    reg [7:0] p00, p01, p02;
    reg [7:0] p10, p11, p12;
    reg [7:0] p20, p21, p22;
    wire [7:0] pixel_out;
    wire out_valid;

    reg [7:0] expected_out [0:3];
    integer idx;
    integer err_count;

    sobel_core dut (
        .clk(clk),
        .rst(rst),
        .in_valid(in_valid),
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .pixel_out(pixel_out),
        .out_valid(out_valid)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        expected_out[0] = 8'd0;
        expected_out[1] = 8'd255;
        expected_out[2] = 8'd255;
        expected_out[3] = 8'd0;

        idx = 0;
        err_count = 0;
        rst = 1'b1;
        in_valid = 1'b0;
        p00 = 8'd0; p01 = 8'd0; p02 = 8'd0;
        p10 = 8'd0; p11 = 8'd0; p12 = 8'd0;
        p20 = 8'd0; p21 = 8'd0; p22 = 8'd0;

        #20;
        @(negedge clk);
        rst = 1'b0;

        in_valid = 1'b1;
        p00 = 8'd100; p01 = 8'd100; p02 = 8'd100;
        p10 = 8'd100; p11 = 8'd100; p12 = 8'd100;
        p20 = 8'd100; p21 = 8'd100; p22 = 8'd100;

        @(negedge clk);
        p00 = 8'd0; p01 = 8'd0; p02 = 8'd200;
        p10 = 8'd0; p11 = 8'd0; p12 = 8'd200;
        p20 = 8'd0; p21 = 8'd0; p22 = 8'd200;

        @(negedge clk);
        p00 = 8'd200; p01 = 8'd200; p02 = 8'd200;
        p10 = 8'd0;   p11 = 8'd0;   p12 = 8'd0;
        p20 = 8'd0;   p21 = 8'd0;   p22 = 8'd0;

        @(negedge clk);
        p00 = 8'd10; p01 = 8'd20; p02 = 8'd30;
        p10 = 8'd10; p11 = 8'd20; p12 = 8'd30;
        p20 = 8'd10; p21 = 8'd20; p22 = 8'd30;

        @(negedge clk);
        in_valid = 1'b0;

        #80;
        if (err_count == 0 && idx == 4)
            $display("ALL 4 PIPELINED TESTS PASSED WITH 0 ERRORS");
        else
            $display("TEST FAILED: %0d errors, %0d outputs checked", err_count, idx);
        $finish;
    end

    always @(negedge clk) begin
        if (out_valid) begin
            if (pixel_out !== expected_out[idx]) begin
                $display("MISMATCH at case %0d: Expected %0d, Got %0d", idx, expected_out[idx], pixel_out);
                err_count = err_count + 1;
            end
            else begin
                $display("PASS at case %0d: Output = %0d", idx, pixel_out);
            end
            idx = idx + 1;
        end
    end
endmodule