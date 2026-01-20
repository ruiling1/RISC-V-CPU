package OPCODE_CONST;
    localparam logic [7:0] R_TYPE = 7'b0110011;
    localparam logic [7:0] I_TYPE_ALU = 7'b0010011;
    localparam logic [7:0] S_TYPE = 7'b0100011; // Memory stores
    localparam logic [7:0] I_TYPE_LD = 7'b0000011; // Memory loads
    localparam logic [7:0] LUI = 7'b0110111; // LUI Instruction
    localparam logic [7:0] AUIPC = 7'b0010111; // AUIPC Instruction
    localparam logic [7:0] BRC = 7'b1100011; // Branch conditional
    localparam logic [7:0] JAL = 7'b1101111; // Jump and link
    localparam logic [7:0] JALR = 7'b1100111; // Jump and link register
endpackage

package SELECT_SIGNALS;
    typedef enum logic [2:0] {
        ALU_IN_B_SELECT_RF_OUT_2,
        ALU_IN_B_SELECT_IMM,
        ALU_IN_B_SELECT_SHAMT,
        ALU_IN_B_SELECT_IMM_STR, // use immediate value in IR for the store instructions
        ALU_IN_B_SELECT_IMM_UJ
    } alu_in_b_select_t;

    typedef enum logic [2:0] {
        ALU_OPCODE_SELECT_IR, // use func3 and func7 in IR
        ALU_OPCODE_SELECT_IR_ONLY_FUNC3, // use func3 and func7 == 0 in IR
        ALU_OPCODE_SELECT_ADD, // func3 == 0, func7 == 0
        ALU_OPCODE_SELECT_SUB, // func3 == 0, func7 == 7'b0100000
        ALU_OPCODE_SELECT_CMP, // func3 == 3'b010, func7 == 0
        ALU_OPCODE_SELECT_UNSIGNED_CMP // func3 == 3'b011, func7 == 0
    } alu_opcode_select_t;

    typedef enum logic [2:0] {
        RF_IN_SELECT_ALU,
        RF_IN_SELECT_MEM,
        RF_IN_SELECT_PC_INC,
        RF_IN_SELECT_IMM_U_TYPE,
        RF_IN_SELECT_IMM_U_TYPE_PC // U type immediate plus program counter
    } rf_in_select_t;

    typedef enum logic [1:0] {
        PC_IN_SELECT_INCR,
        PC_IN_SELECT_IMM, // used for SB and UJ type instructions
        PC_IN_SELECT_ALU
    } pc_in_select_t;

endpackage

