module FPGA_TOP(
        input logic signed [15:0] SW,
        input logic CLK_100MHZ,
        output logic [6:0] D0_SEG,
        output logic [3:0] D0_AN,
        output logic [6:0] D1_SEG,
        output logic [3:0] D1_AN,
        output logic [15:0] LED
    );
    
    logic rst_n = SW[0];

    logic clk_1hz, clk_1000hz;
    clock_div #(
        .DIVISOR(50000000)
    ) clock_divider_1Hz (
        .rst_n(rst_n),
        .clk_in(CLK_100MHZ),
        .clk_out(clk_1hz)
    );
    clock_div #(
        .DIVISOR(50000)
    ) clock_divider_1000Hz (
        .rst_n(rst_n),
        .clk_in(CLK_100MHZ),
        .clk_out(clk_1000hz)
    );
    


  


    logic mem_ready, mem_read_en;
    logic [3:0] mem_write_en;
    logic [31:0] mem_data, mem_data_in, mem_data_out, mem_addr;
    logic [15:0] mem_addr1, mem_data1;
    
    assign mem_addr1 = mem_addr[15:0];
    assign mem_data1 = mem_data[15:0];
    
    always_comb begin
        if (|mem_write_en)
            mem_data = mem_data_out;
        else
            mem_data = mem_data_in;
    end

    CPU_RISV CPU_RISV_inst  (
        .clk(clk_1hz),
        .rst_n(rst_n),
        .mem_addr(mem_addr),
        .mem_data_in(mem_data_in),
        .mem_ready(mem_ready),
        .mem_data_out(mem_data_out),
        .mem_read_en(mem_read_en),
        .mem_write_en(mem_write_en)
    );

    display_top display_inst0 (
      .clk_1k(clk_1000hz),
      .rst_n(rst_n),
      .data_in(mem_addr1),
      .an(D0_AN),
      .seg(D0_SEG)
    );
    
    display_top display_inst1 (
      .clk_1k(clk_1000hz),
      .rst_n(rst_n),
      .data_in(mem_data1),
      .an(D1_AN),
      .seg(D1_SEG)
    );
    
    
    
    assign LED[15] = clk_1hz;
    assign LED[1] = mem_ready;
    assign LED[2] = mem_read_en;
    assign LED[7:4] = mem_write_en;

endmodule
