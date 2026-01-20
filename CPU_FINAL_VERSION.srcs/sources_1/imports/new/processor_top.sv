// ============================================================
// Module: riscv_processor_top
// Description:
//   Top-level integration of controller and datapath
//   for the RISC-V CPU core.
// ============================================================

module riscv_processor_top (
    input  logic        clk,
    input  logic        rst_n,

    // ---------- Memory interface ----------
    input  logic [31:0] mem_data_in,
    input  logic        mem_ready,
    output logic [31:0] mem_data_out,
    output logic [31:0] mem_addr,
    output logic        mem_read_en,
    output logic [3:0]  mem_write_en
);

    // --------------------------------------------------------
    // Internal connection signals between controller and datapath
    // --------------------------------------------------------
    logic ctrl_ir_load_en;
    logic [6:0] core_ir_opcode;
    logic [2:0] core_ir_func3;
    logic ctrl_pc_load_en;
    logic ctrl_pc_inc_sel;
    logic ctrl_rf_write_en_n;
    logic ctrl_rf_chip_en;
    logic [2:0] ctrl_alu_in_b_sel;
    logic [2:0] ctrl_alu_opcode_sel;
    logic ctrl_alu_reg_load_en;
    logic ctrl_mem_addr_sel;
    logic [2:0] ctrl_rf_in_sel;
    logic [1:0] ctrl_pc_in_sel;

    logic dp_alu_flag_overflow;
    logic dp_alu_flag_negative;
    logic dp_alu_flag_zero;

    // --------------------------------------------------------
    // Controller Instance
    // --------------------------------------------------------
    processor_controller_prefixed controller_inst (
        .clk                  (clk),
        .rst_n                (rst_n),

        // memory interface
        .ctrl_mem_read_en     (mem_read_en),
        .ctrl_mem_write_en    (mem_write_en),
        .core_mem_ready       (mem_ready),

        // datapath feedback
        .core_ir_opcode       (core_ir_opcode),
        .core_ir_func3        (core_ir_func3),
        .core_alu_flag_overflow (dp_alu_flag_overflow),
        .core_alu_flag_negative (dp_alu_flag_negative),
        .core_alu_flag_zero     (dp_alu_flag_zero),

        // control outputs
        .ctrl_ir_load_en      (ctrl_ir_load_en),
        .ctrl_pc_load_en      (ctrl_pc_load_en),
        .ctrl_pc_in_sel       (ctrl_pc_in_sel),
        .ctrl_pc_inc_sel      (ctrl_pc_inc_sel),
        .ctrl_rf_write_en_n   (ctrl_rf_write_en_n),
        .ctrl_rf_chip_en      (ctrl_rf_chip_en),
        .ctrl_alu_in_b_sel    (ctrl_alu_in_b_sel),
        .ctrl_alu_opcode_sel  (ctrl_alu_opcode_sel),
        .ctrl_alu_reg_load_en (ctrl_alu_reg_load_en),
        .ctrl_mem_addr_sel    (ctrl_mem_addr_sel),
        .ctrl_rf_in_sel       (ctrl_rf_in_sel)
    );

    // --------------------------------------------------------
    // Datapath Instance
    // --------------------------------------------------------
    processor_dp datapath_inst (
        .clk                  (clk),
        .rst_n                (rst_n),

        // memory interface
        .mem_addr          (mem_addr),
        .mem_data_in       (mem_data_in),
        .mem_data_out      (mem_data_out),

        // feedback to controller
        .dp_ir_opcode         (core_ir_opcode),
        .dp_ir_func3          (core_ir_func3),

        // control signals from controller
        .ctrl_ir_load_en      (ctrl_ir_load_en),
        .ctrl_pc_load_en      (ctrl_pc_load_en),
        .ctrl_pc_in_sel       (ctrl_pc_in_sel),
        .ctrl_pc_inc_sel      (ctrl_pc_inc_sel),
        .ctrl_rf_write_en_n   (ctrl_rf_write_en_n),
        .ctrl_rf_chip_en      (ctrl_rf_chip_en),
        .ctrl_alu_in_b_sel    (ctrl_alu_in_b_sel),
        .ctrl_alu_opcode_sel  (ctrl_alu_opcode_sel),
        .ctrl_alu_reg_load_en (ctrl_alu_reg_load_en),
        .ctrl_mem_addr_sel    (ctrl_mem_addr_sel),
        .ctrl_rf_in_sel       (ctrl_rf_in_sel),

        // ALU flags feedback
        .dp_alu_flag_overflow (dp_alu_flag_overflow),
        .dp_alu_flag_negative (dp_alu_flag_negative),
        .dp_alu_flag_zero     (dp_alu_flag_zero)
    );

endmodule
