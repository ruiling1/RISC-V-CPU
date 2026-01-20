module register #(
  BITWIDTH = 32
) (
  input logic clk,
  input logic rst_n,
  input logic load_en,
  input logic [BITWIDTH-1:0] in,
  output logic [BITWIDTH-1:0] out 
);
	always_ff @(posedge clk or negedge rst_n) begin
		if(!rst_n)
			out <= 0;
		else if (load_en)
			out <= in;
	end
endmodule
