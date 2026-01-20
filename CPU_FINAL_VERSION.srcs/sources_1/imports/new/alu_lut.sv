// ALU LUT for R type, Register to Register instructions
module alu_lut_R_type(
    input logic [2:0] func3,
    input logic [6:0] func7,
    output logic [2:0] opcode
);
    always_comb begin
        opcode = '0;
        // TODO: set opcode based on func3 and func7
    end
endmodule
