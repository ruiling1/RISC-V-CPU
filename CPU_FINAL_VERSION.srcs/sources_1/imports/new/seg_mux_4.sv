module seg_mux_4 (
    input  logic clk_1k,
    input  logic rst_n,
    input  logic [6:0] seg0, seg1, seg2, seg3,
    output logic [6:0] seg,
    output logic [3:0] an
);
    logic [1:0] sel;

    always_ff @(posedge clk_1k or negedge rst_n) begin
        if (!rst_n)
            sel <= 0;
        else
            sel <= sel + 1;
    end

    always_comb begin
        case (sel)
            2'b00: begin seg = seg0; an = 4'b0111; end // 显示个位
            2'b01: begin seg = seg1; an = 4'b1011; end // 显示十位
            2'b10: begin seg = seg2; an = 4'b1101; end // 显示百位
            2'b11: begin seg = seg3; an = 4'b1110; end // 显示千位
            default: begin seg = 7'b1111111; an = 4'b1111; end
        endcase
    end
endmodule
