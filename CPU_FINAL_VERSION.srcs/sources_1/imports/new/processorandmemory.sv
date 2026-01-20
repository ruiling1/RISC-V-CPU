module CPU_RISV(
    input logic clk,
    input logic rst_n,
    
    output logic [31:0] mem_addr,
    output logic [31:0] mem_data_in,
    
    //control signal for LEDs
    output logic mem_ready,
    output logic [31:0] mem_data_out,
    output logic mem_read_en,
    output logic [3:0] mem_write_en
    );

    
    riscv_processor_top riscv_processor_top_inst (
        .clk(clk),
        .rst_n(rst_n),

        .mem_addr(mem_addr),
        .mem_ready(mem_ready),
        .mem_read_en(mem_read_en),
        .mem_data_in(mem_data_in),
        .mem_data_out(mem_data_out),
        .mem_write_en(mem_write_en)
    );

    riscv_memory riscv_memory_inst (
        .clk(clk),
        .rst_n(rst_n),
        .addr(mem_addr),
        .data_out(mem_data_in),
        .data_in(mem_data_out),
        .write_en(mem_write_en),
        .mem_ready(mem_ready),
        .read_en(mem_read_en)
    );


endmodule
