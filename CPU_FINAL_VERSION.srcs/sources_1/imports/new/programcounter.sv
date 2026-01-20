// program counter
module programcounter #(
    BITWIDTH = 16
) (
    input logic clk,
    input logic rst_n,
    input logic increment_or_overwrite,
    input logic load_en,
    input logic [BITWIDTH-1:0] overwrite_pc,
    output logic [BITWIDTH-1:0] pc 
);
    register #(.BITWIDTH(32)) pc_reg (
        .clk(clk),
        .rst_n(rst_n),
        .load_en(load_en),
        .in(increment_or_overwrite ? pc + 4 : overwrite_pc),
        .out(pc)
    );

endmodule
