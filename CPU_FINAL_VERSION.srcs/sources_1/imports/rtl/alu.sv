module alu #(
    BW = 32
) (
    input logic signed [BW-1:0] in_a,
    input logic signed [BW-1:0] in_b,
    input logic [2:0] func3,
    input logic [6:0] func7,
    output logic signed [BW-1:0] out,
    output logic [2:0] flags // {overflow, negative, zero}
);
	
    always_comb begin
        out = '0;
        flags[2] = 1'b0;
        case (func3)
            3'b000: if(func7 == 7'd0) begin
                      out = in_a + in_b;
                      flags[2] = (in_a[BW-1] && in_b[BW-1] && !out[BW-1]) ||
                                 (!in_a[BW-1] && !in_b[BW-1] && out[BW-1]);
                  end else begin
                      out = in_a - in_b;
                      flags[2] = (!in_a[BW-1] && in_b[BW-1] && out[BW-1]) ||
                                 (in_a[BW-1] && !in_b[BW-1] && !out[BW-1]);
                  end
            3'b010: out = in_a < in_b;
            3'b011: out = {1'b0, in_a} < {1'b0, in_b}; // unsigned
            3'b100: out = in_a ^ in_b;
            3'b001: out = in_a << in_b;
            3'b101: if(func7 == 7'd0)
                      out = in_a >> in_b;
                    else
                      out = in_a >>> in_b;
            3'b110: out = in_a | in_b;
            3'b111: out = in_a & in_b;
            default: out = '0;
        endcase
    end

	assign flags[1] = out[BW-1];
	assign flags[0] = ~|out;
endmodule





