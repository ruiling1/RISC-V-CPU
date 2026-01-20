`timescale 1ns / 1ps

module tb;
    logic clk;
    logic rst_n;

    CPU_RISV CPU_RISV_inst (
        .clk(clk),
        .rst_n(rst_n)
    //    .override(1'b0)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        @(negedge clk)
        rst_n = 0;
        @(negedge clk)
        rst_n = 1;
        #10us;
        @(negedge clk)
        rst_n = 0;
        @(negedge clk)
        rst_n = 1;
        #20us;
        @(negedge clk)
        rst_n = 0;
        @(negedge clk)
        rst_n = 1;
    end


endmodule
