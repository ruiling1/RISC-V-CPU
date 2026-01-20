module processor_dp (
    input  logic clk,
    input  logic rst_n,

    // -------- Memory interface --------
    input  logic [31:0] mem_data_in,
    output logic [31:0] mem_data_out,
    output logic [31:0] mem_addr,

    // -------- Control signals --------
    input  logic ctrl_ir_load_en,
    input  logic ctrl_pc_load_en,
    input  logic ctrl_pc_inc_sel,
    input  logic [1:0]  ctrl_pc_in_sel,     // from PC_IN_SELECT_*
    input  logic ctrl_rf_write_en_n,
    input  logic ctrl_rf_chip_en,
    input  logic [2:0]  ctrl_alu_in_b_sel,  // from ALU_IN_B_SELECT_*
    input  logic [2:0]  ctrl_alu_opcode_sel,// from ALU_OPCODE_SELECT_*
    input  logic ctrl_alu_reg_load_en,
    input  logic ctrl_mem_addr_sel,
    input  logic [2:0]  ctrl_rf_in_sel,     // from RF_IN_SELECT_*

    // -------- Feedback outputs --------
    output logic [2:0] dp_ir_func3,
    output logic [6:0] dp_ir_opcode,
    output logic dp_alu_flag_overflow,
    output logic dp_alu_flag_negative,
    output logic dp_alu_flag_zero
);

    // --------------------------------------------------------
    // Program Counter (PC)
    // --------------------------------------------------------
    logic [31:0] dp_pc_out, dp_pc_overwrite, dp_pc_plus4, dp_pc_next;
    assign dp_pc_plus4 = dp_pc_out + 32'd4;
    assign dp_pc_overwrite = alu_out & ~32'h3; // align

    register #(.BITWIDTH(32)) pc_reg (
        .clk     (clk),
        .rst_n   (rst_n),
        .load_en (ctrl_pc_load_en),
        .in      (dp_pc_next),
        .out     (dp_pc_out)
    );

    // next PC select mux
    always_comb begin
        dp_pc_next = '0;
        case (ctrl_pc_in_sel)
            2'b00: dp_pc_next = dp_pc_plus4;
            2'b10: dp_pc_next = dp_pc_overwrite;//JALR
            2'b01: dp_pc_next = dp_pc_out + (ctrl_pc_inc_sel ? dp_ir_imm_sb : dp_ir_imm_uj);//pc+imm
            default: dp_pc_next = dp_pc_plus4;
        endcase
    end

    // --------------------------------------------------------
    // Instruction Register (IR)
    // --------------------------------------------------------
    logic [31:0] dp_ir;
    register #(.BITWIDTH(32)) ir_inst (
        .clk     (clk),
        .rst_n   (rst_n),
        .load_en (ctrl_ir_load_en),
        .in      (mem_data_in),
        .out     (dp_ir)
    );

    // --------------------------------------------------------
    // Immediate Generator
    // --------------------------------------------------------
    logic [6:0] dp_ir_func7;
    logic [4:0] dp_ir_rs1, dp_ir_rs2, dp_ir_rd;
    logic signed [11:0] dp_ir_imm;
    logic [19:0] dp_ir_imm_u_type;
    logic signed [31:0] dp_ir_imm_sb;
    logic signed [31:0] dp_ir_imm_uj;

    imm_gen imm_gen_inst (
        .instruction (dp_ir),
        .ir_func7    (dp_ir_func7),
        .ir_rs1      (dp_ir_rs1),
        .ir_rs2      (dp_ir_rs2),
        .ir_rd       (dp_ir_rd),
        .ir_imm      (dp_ir_imm),
        .ir_imm_u_type (dp_ir_imm_u_type),
        .ir_imm_sb   (dp_ir_imm_sb),
        .ir_imm_uj   (dp_ir_imm_uj),
        .ir_opcode   (dp_ir_opcode),
        .ir_func3    (dp_ir_func3)
    );

    // --------------------------------------------------------
    // Register File
    // --------------------------------------------------------
    logic [31:0] dp_rf_out_1, dp_rf_out_2, dp_rf_data_in;
    rf #(.BW(32), .DEPTH(32)) rf_inst (
        .clk        (clk),
        .rst_n      (rst_n),
        .data_in    (dp_rf_data_in),
        .read_addr_1(dp_ir_rs1),
        .read_addr_2(dp_ir_rs2),
        .write_addr (dp_ir_rd),
        .write_en_n (ctrl_rf_write_en_n),
        .chip_en    (ctrl_rf_chip_en),
        .data_out_1 (dp_rf_out_1),
        .data_out_2 (dp_rf_out_2)
    );

    // --------------------------------------------------------
    // ALU Input Select
    // --------------------------------------------------------
    logic [31:0] dp_alu_in_b, alu_out;
    logic [2:0] dp_alu_func3;
    logic [6:0] dp_alu_func7;

    always_comb begin
        dp_alu_in_b = '0;
        case (ctrl_alu_in_b_sel)
            3'b000: dp_alu_in_b = dp_rf_out_2; //get rf
            3'b001: dp_alu_in_b = dp_ir_imm; //get imm
            3'b011: dp_alu_in_b = {27'b0, dp_ir_rs2}; //
            3'b010: dp_alu_in_b = {dp_ir_func7, dp_ir_rd};
            default: dp_alu_in_b = dp_rf_out_2;
        endcase
    end

    // ALU opcode selection
    always_comb begin
        dp_alu_func3 = '0;
        dp_alu_func7 = '0;
        case (ctrl_alu_opcode_sel)
            3'b000: begin // from instruction
                dp_alu_func3 = dp_ir_func3;
                dp_alu_func7 = dp_ir_func7;
            end
            3'b101: dp_alu_func3 = dp_ir_func3;
            3'b001: begin dp_alu_func3 = '0; dp_alu_func7 = '0; end
            3'b010: begin dp_alu_func3 = '0; dp_alu_func7 = 7'b0100000; end
            3'b011: dp_alu_func3 = 3'b010;
            3'b100: dp_alu_func3 = 3'b011;
            default: begin dp_alu_func3 = dp_ir_func3; dp_alu_func7 = dp_ir_func7; end
        endcase
    end

    // --------------------------------------------------------
    // ALU
    // --------------------------------------------------------
    alu #(.BW(32)) alu_inst (
        .in_a  (dp_rf_out_1),
        .in_b  (dp_alu_in_b),
        .func3 (dp_alu_func3),
        .func7 (dp_alu_func7),
        .out   (alu_out),
        .flags ({dp_alu_flag_overflow, dp_alu_flag_negative, dp_alu_flag_zero})
    );

    // --------------------------------------------------------
    // ALU Result Register
    // --------------------------------------------------------
    logic [31:0] dp_alu_reg;
    register #(.BITWIDTH(32)) alu_reg_inst (
        .clk     (clk),
        .rst_n   (rst_n),
        .load_en (ctrl_alu_reg_load_en),
        .in      (alu_out),
        .out     (dp_alu_reg)
    );

    // --------------------------------------------------------
    // Memory input strip (sign/zero extend)
    // -------------------------------------------------------- 
    //for load！！！！！！！
    logic [31:0] dp_mem_in_load;
    always_comb begin
        dp_mem_in_load = '0;
        case (dp_ir_func3)
            3'b000: dp_mem_in_load = {{24{mem_data_in[7]}},  mem_data_in[7:0]};
            3'b001: dp_mem_in_load = {{16{mem_data_in[15]}}, mem_data_in[15:0]};
            3'b010: dp_mem_in_load = mem_data_in;
            3'b100: dp_mem_in_load = {{24{1'b0}}, mem_data_in[7:0]};
            3'b101: dp_mem_in_load = {{16{1'b0}}, mem_data_in[15:0]};
            default: dp_mem_in_load = mem_data_in;
        endcase
    end

    // --------------------------------------------------------
    // Memory address and register write-back logic
    // --------------------------------------------------------
    assign mem_addr = ctrl_mem_addr_sel ? dp_pc_out : dp_alu_reg;//normal or store
    assign mem_data_out = dp_rf_out_2;//store

    always_comb begin
        dp_rf_data_in = '0;
        case (ctrl_rf_in_sel)
            3'b000: dp_rf_data_in = alu_out;// R/I type
            3'b001: dp_rf_data_in = dp_mem_in_load; //LOAD type
            3'b100: dp_rf_data_in = dp_pc_plus4;//UJ_type,JAL
            3'b010: dp_rf_data_in = dp_ir_imm_u_type << 12; //u_type,LUI
            3'b011: dp_rf_data_in = (dp_ir_imm_u_type << 12) + dp_pc_out;//u_type,AUIPC
            default: dp_rf_data_in = alu_out;
        endcase
    end

endmodule
