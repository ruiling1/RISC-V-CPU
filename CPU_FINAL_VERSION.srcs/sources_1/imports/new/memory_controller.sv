
module memory_controller (
    input  logic clk,
    input  logic rst_n,

    // ---------- Control inputs ----------
    input  logic read_en,   // read request from CPU/controller
    input  logic write_en,  // write request (any byte active)

    // ---------- Outputs ----------
    output logic ena,        // enable signal to memory
    output logic mem_ready   // ready flag back to CPU
);

    // --------------------------------------------------------
    // FSM state encoding
    // --------------------------------------------------------
    typedef enum logic [1:0] {
        IDLE = 2'd0,   // waiting for request
        READ = 2'd1,   // reading in progress
        DONE = 2'd2    // read complete
    } state_t;

    state_t p_state, n_state;

    // --------------------------------------------------------
    // Next-state logic
    // --------------------------------------------------------
    always_comb begin
        n_state = IDLE;
        case (p_state)
            IDLE: n_state = read_en ? READ : IDLE; // start read if requested
            READ: n_state = DONE;                  // next cycle: done
            DONE: n_state = IDLE;                  // return to idle
        endcase
    end

    // --------------------------------------------------------
    // State register (sequential)
    // --------------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            p_state <= IDLE;
        else
            p_state <= n_state;
    end

    // --------------------------------------------------------
    // Output logic
    // --------------------------------------------------------
    assign ena = 1'b1;  // memory always enabled

    // mem_ready asserted:
    //   - when a write is issued (write_en=1 and controller idle)
    //   - or when a read operation reaches DONE state
    assign mem_ready = (p_state == DONE) ||
                       ((p_state == IDLE) && write_en);

endmodule
