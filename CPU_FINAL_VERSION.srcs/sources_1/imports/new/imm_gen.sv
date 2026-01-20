module imm_gen(

input [31:0] instruction,
    
output logic [6:0] ir_func7,
output logic [2:0]ir_func3,
output logic [6:0] ir_opcode,
output logic [4:0] ir_rs1, ir_rs2, ir_rd,
output logic signed [11:0] ir_imm,
output logic [19:0] ir_imm_u_type,
output logic signed [31:0] ir_imm_sb,
output logic signed [31:0] ir_imm_uj
    );
       
    assign ir_func7 = instruction[31:25];
    assign ir_opcode = instruction[6:0];
    assign ir_func3 = instruction[14:12];
    assign ir_rs1 = instruction[19:15];
    assign ir_rs2 = instruction[24:20];
    assign ir_rd = instruction[11:7];
    assign ir_imm = instruction[31:20];
    assign ir_imm_u_type = instruction[31:12]; // imm used in U-type instructions
    assign ir_imm_sb = {{19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0};
    assign ir_imm_uj = {{11{instruction[31]}}, instruction[31], instruction[19:12], instruction[20], instruction[30:21], 1'b0};


endmodule
