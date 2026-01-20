`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/08/2025 05:53:25 PM
// Design Name: 
// Module Name: memory_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module memory_tb(

    );
    logic [31:0] addr;
    logic [31:0] write_data;
    logic [3:0] write_en;
    logic read_en;
    logic clk;
    logic rst_n;
    logic [31:0] read_data;
    logic mem_ready;

    sram_memory sram_memory_inst (
      .addr(addr),
      .write_data(write_data),
      .write_en(write_en),
      .read_en(read_en),
      .clk(clk),
      .rst_n(rst_n),
      .read_data(read_data),
      .mem_ready(mem_ready)
    );

    
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end
    
    
    initial begin
        @(negedge clk)
        read_en = '1;
        addr = '0;
        @(negedge clk)
        @(negedge clk)
        @(negedge clk)
        @(negedge clk)
        @(negedge clk)
        read_en = '0;
        @(negedge clk)
        @(negedge clk)
        @(negedge clk)
        @(negedge clk)
//        addra = addra + 1;
//        wea = 0'b0001;
//        dina = 0'hFFEEDDEE;
//        @(posedge clka)
        
//        addra = addra + 1;
//        wea = 0'b1001;
//        @(negedge clka)
//        addra = addra + 1;
//        wea = 0'b1011;
//        @(negedge clka)
//        addra = addra + 1;
//        wea = 0'b0101;
//        @(negedge clka)
//        addra = addra + 1;
//        wea = 0'b1010;
        
        $stop;
    
    end
endmodule
