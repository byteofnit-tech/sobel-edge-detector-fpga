`timescale 1ns / 1ps

module tb_sobel_top;
    parameter WIDTH = 160;
    parameter HEIGHT = 120;
    parameter TOTAL_PIXELS = 19200;

    reg clk;
    reg rst;
    reg in_valid;
    reg [7:0] pixel_in;
    wire [7:0] pixel_out;
    wire out_valid;

    reg [7:0] img_mem [0:TOTAL_PIXELS-1];
    reg [7:0] golden_mem [0:TOTAL_PIXELS-1];
    reg [7:0] hw_mem [0:TOTAL_PIXELS-1];

    integer i;
    integer out_r;
    integer out_c;
    integer checked_cnt;
    integer err_count;
    integer fd;

    sobel_top #(
        .IMG_WIDTH(WIDTH),
        .THRESHOLD(12'd100)
    ) dut (
        .clk(clk),
        .rst(rst),
        .in_valid(in_valid),
        .pixel_in(pixel_in),
        .pixel_out(pixel_out),
        .out_valid(out_valid)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $readmemh("input_image.hex", img_mem);
        $readmemh("golden_sobel.hex", golden_mem);

        for (i = 0; i < TOTAL_PIXELS; i = i + 1)
            hw_mem[i] = 8'd0;

        rst = 1'b1;
        in_valid = 1'b0;
        pixel_in = 8'd0;
        out_r = 1;
        out_c = 1;
        checked_cnt = 0;
        err_count = 0;

        #20;
        @(negedge clk);
        rst = 1'b0;

        for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin
            in_valid = 1'b1;
            pixel_in = img_mem[i];
            @(negedge clk);
        end

        in_valid = 1'b0;
        #100;

        fd = $fopen("verilog_output.hex", "w");
        for (i = 0; i < TOTAL_PIXELS; i = i + 1)
            $fdisplay(fd, "%02X", hw_mem[i]);
        $fclose(fd);

        if (err_count == 0 && checked_cnt == (HEIGHT - 2) * (WIDTH - 2))
            $display("FULL IMAGE PASSED: %0d pixels matched Golden Model with 0 errors", checked_cnt);
        else
            $display("FAILED: %0d errors out of %0d pixels checked", err_count, checked_cnt);
        $finish;
    end

    always @(negedge clk) begin
        if (out_valid) begin
            hw_mem[out_r * WIDTH + out_c] = pixel_out;
            if (pixel_out !== golden_mem[out_r * WIDTH + out_c]) begin
                if (err_count < 10)
                    $display("MISMATCH at (%0d,%0d): Expected %0d, Got %0d", out_r, out_c, golden_mem[out_r * WIDTH + out_c], pixel_out);
                err_count = err_count + 1;
            end
            checked_cnt = checked_cnt + 1;

            if (out_c == WIDTH - 2) begin
                out_c = 1;
                out_r = out_r + 1;
            end
            else begin
                out_c = out_c + 1;
            end
        end
    end
endmodule