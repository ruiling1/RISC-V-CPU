module rf #(
  parameter BW = 32,
  parameter DEPTH = 32
)(
	input  logic                     clk,
	input  logic                     rst_n,
	input  logic signed [31:0]     data_in,
	input  logic [4:0] read_addr_1,
	input  logic [4:0] read_addr_2,
	input  logic [4:0] write_addr,
	input  logic                     write_en_n,
	input  logic                     chip_en,
	output logic signed [31:0]     data_out_1,
	output logic signed [31:0]     data_out_2
);

	logic [31:0] regs [32];

	assign data_out_1 = chip_en ? regs[read_addr_1] : 0;
	assign data_out_2 = chip_en ? regs[read_addr_2] : 0;

	always_ff @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			for (int i = 0; i < 32; i++) begin
				regs[i] <= '0;
			end
		end else if (!write_en_n && chip_en && |write_addr) begin
			regs[write_addr] <= data_in;
		end
	end

endmodule
