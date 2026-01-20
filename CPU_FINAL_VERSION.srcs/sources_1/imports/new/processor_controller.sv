// ============================================================
// Module: processor_controller_prefixed
// Description:
//   Control unit FSM for RISC-V CPU
//   Generates control signals for datapath and memory.
// ============================================================

module processor_controller_prefixed (
    input  logic clk,
    input  logic rst_n,

    // memory interface
    output logic ctrl_mem_read_en,
    output logic [3:0] ctrl_mem_write_en,
    input  logic core_mem_ready,

    // datapath feedback inputs
    input  logic [6:0] core_ir_opcode,
    input  logic [2:0] core_ir_func3,
    input  logic core_alu_flag_overflow,
    input  logic core_alu_flag_negative,
    input  logic core_alu_flag_zero,

    // control outputs to datapath
    output logic ctrl_ir_load_en,
    output logic ctrl_pc_load_en,
    output logic [1:0] ctrl_pc_in_sel,
    output logic ctrl_pc_inc_sel,
    output logic ctrl_rf_write_en_n,
    output logic ctrl_rf_chip_en,
    output logic [2:0] ctrl_alu_in_b_sel,
    output logic [2:0] ctrl_alu_opcode_sel,
    output logic ctrl_alu_reg_load_en,
    output logic ctrl_mem_addr_sel,
    output logic [2:0] ctrl_rf_in_sel
);

    // --------------------------------------------------------
    // FSM state definition
    // --------------------------------------------------------
    typedef enum logic [2:0] { //the 3 states
        CTRL_FETCH,
        CTRL_EXEC1,
        CTRL_EXEC2
    } ctrl_state_t;

    ctrl_state_t core_next_state, core_present_state;

    // --------------------------------------------------------
    // State register
    // --------------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            core_present_state <= CTRL_FETCH;
        else
            core_present_state <= core_next_state;
    end


    // --------------------------------------------------------
    // Next state logic
    // --------------------------------------------------------
    always_comb begin
        core_next_state = CTRL_FETCH; //set default
        case (core_present_state)
            CTRL_FETCH:
                core_next_state = core_mem_ready ? CTRL_EXEC1 : CTRL_FETCH; //fecch to exe1

            CTRL_EXEC1: case (core_ir_opcode)
                7'b0110011, // R-type
                7'b0010011, // I-type ALU
                7'b0010111, // AUIPC
                7'b1100011, // BRC
                7'b0110111, // LUI
                7'b1101111: // JAL
                    core_next_state = CTRL_FETCH;//for those instructions, only exe1

                7'b0100011, // S-type
                7'b0000011: // I-type LD
                    core_next_state = CTRL_EXEC2;// for load/store exe2 

                default: core_next_state = CTRL_FETCH;
            endcase

            CTRL_EXEC2:  //store/load done
                core_next_state = core_mem_ready ? CTRL_FETCH : CTRL_EXEC2;
        endcase
    end

    // --------------------------------------------------------
    // Derived control enables
    // --------------------------------------------------------
    
    assign ctrl_ir_load_en      = (core_present_state == CTRL_FETCH) && core_mem_ready;
    assign ctrl_rf_chip_en      = 1'b1;
    assign ctrl_alu_reg_load_en = (core_present_state == CTRL_EXEC1);
    assign ctrl_mem_addr_sel    = (core_present_state == CTRL_FETCH) || (core_present_state == CTRL_EXEC1);

    // --------------------------------------------------------
    // Main control logic
    // --------------------------------------------------------
    always_comb begin
        // Default values
        ctrl_mem_read_en        = 1'b0;
        ctrl_pc_load_en         = 1'b0;
        ctrl_rf_write_en_n      = 1'b1;
        ctrl_pc_in_sel          = 2'b00;
        ctrl_pc_inc_sel         = 1'b1;
        ctrl_alu_in_b_sel       = 3'b000;
        ctrl_alu_opcode_sel     = 3'b000;
        ctrl_mem_write_en       = 4'b0000;
        ctrl_rf_in_sel          = 3'b000;

        case (core_present_state)

            // ===================== FETCH =====================
            CTRL_FETCH: begin
                ctrl_mem_read_en = 1'b1;
            end

            // ===================== EXEC1 =====================
            CTRL_EXEC1: case (core_ir_opcode)

                // R-type
                7'b0110011: begin 
                    ctrl_pc_load_en    = 1'b1; //refresh pc
                    ctrl_rf_write_en_n = 1'b0;// write to rf
                end

                // I-type ALU
                7'b0010011: begin
                    ctrl_pc_load_en    = 1'b1;//refresh pc
                    ctrl_rf_write_en_n = 1'b0;//write to rf
                    if (core_ir_func3 == 3'b001 || core_ir_func3 == 3'b101) //shamt
                        ctrl_alu_in_b_sel = 3'b011;
                    else begin
                        ctrl_alu_opcode_sel = 3'b101; //go for select imm
                        ctrl_alu_in_b_sel   = 3'b001;
                    end
                end

                // Store (S-type)
                7'b0100011: begin
                    ctrl_alu_in_b_sel   = 3'b010; //go for imm
                    ctrl_alu_opcode_sel = 3'b001;
                end

                // Load (I-type LD)
                7'b0000011: begin
                    ctrl_alu_in_b_sel   = 3'b001;//go for imm
                    ctrl_alu_opcode_sel = 3'b001;
                end

                // LUI
                7'b0110111: begin  
                    ctrl_pc_load_en     = 1'b1; //pc load
                    ctrl_rf_in_sel      = 3'b010;//imm<<12
                    ctrl_rf_write_en_n  = 1'b0;//write to rf
                end

                // AUIPC
                7'b0010111: begin
                    ctrl_pc_load_en     = 1'b1;
                    ctrl_rf_in_sel      = 3'b011;//pc+imm<<12
                    ctrl_rf_write_en_n  = 1'b0;
                end

                // Branch (BRC)
                7'b1100011: begin
                    ctrl_pc_load_en     = 1'b1; //default
                    ctrl_pc_in_sel      = 2'b00;
                    ctrl_pc_inc_sel     = 1'b1;//sel for branch
                    case (core_ir_func3)//beq
                        3'b000: begin
                            ctrl_alu_opcode_sel = 3'b010;
                            if (core_alu_flag_zero)
                                ctrl_pc_in_sel = 2'b01;
                        end
                        3'b001: begin//ben
                            ctrl_alu_opcode_sel = 3'b010;
                            if (!core_alu_flag_zero)
                                ctrl_pc_in_sel = 2'b01;
                        end
                        3'b100: begin//blt
                            ctrl_alu_opcode_sel = 3'b011;
                            if (!core_alu_flag_zero)
                                ctrl_pc_in_sel = 2'b01;
                        end
                        3'b101: begin//bge
                            ctrl_alu_opcode_sel = 3'b011;
                            if (core_alu_flag_zero)
                                ctrl_pc_in_sel = 2'b01;
                        end
                        3'b110: begin//bltu
                            ctrl_alu_opcode_sel = 3'b100;
                            if (!core_alu_flag_zero)
                                ctrl_pc_in_sel = 2'b01;
                        end
                        3'b111: begin//bgeu
                            ctrl_alu_opcode_sel = 3'b100;
                            if (core_alu_flag_zero)
                                ctrl_pc_in_sel = 2'b01;
                        end
                    endcase
                end

                // JAL
                7'b1101111: begin
                    ctrl_pc_load_en     = 1'b1;
                    ctrl_pc_in_sel      = 2'b01;//pc + imm
                    ctrl_pc_inc_sel     = 1'b0;
                    ctrl_rf_in_sel      = 3'b100;//pc+4 for rf
                    ctrl_rf_write_en_n  = 1'b0;
                end

                // JALR
                7'b1100111: begin
                    ctrl_pc_load_en     = 1'b1;
                    ctrl_alu_in_b_sel   = 3'b001;//imm
                    ctrl_alu_opcode_sel = 3'b001;
                    ctrl_pc_in_sel      = 2'b10;//rf1+imm & ~0b11
                    ctrl_rf_in_sel      = 3'b100;//pc+4 for rf
                    ctrl_rf_write_en_n  = 1'b0;
                end

                default: ctrl_pc_load_en = 1'b1;
            endcase

            // ===================== EXEC2 =====================
            CTRL_EXEC2: case (core_ir_opcode)
                7'b0100011: begin
                    ctrl_pc_load_en = 1'b1;
                    case (core_ir_func3) //logic for store
                        3'b000: ctrl_mem_write_en = 4'b0001;  //store byte
                        3'b001: ctrl_mem_write_en = 4'b0011;  //store half word
                        3'b010: ctrl_mem_write_en = 4'b1111;  //store word
                        default: ctrl_mem_write_en = 4'b0000;
                    endcase
                end
                7'b0000011: begin //logic for load
                    ctrl_mem_read_en   = 1'b1; //read target data
                    ctrl_rf_in_sel     = 3'b001;//data from memory to rf
                    ctrl_rf_write_en_n = !core_mem_ready;//write enable
                    ctrl_pc_load_en    = core_mem_ready;//load next pc
                end
            endcase
        endcase
    end
endmodule
