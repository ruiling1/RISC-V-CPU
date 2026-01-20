module display_top(

input clk_1k,
input rst_n,
input [15:0] data_in,

output [3:0]an,
output [6:0]seg
);

logic [6:0] seg0;
logic [6:0] seg1;
logic [6:0] seg2;
logic [6:0] seg3;

seg_mux_4 seg_mux_4_inst(

  .clk_1k(clk_1k),
  .rst_n(rst_n),
  .seg0(seg0),
  .seg1(seg1),
  .seg2(seg2),
  .seg3(seg3),
  .seg(seg),
  .an(an)
);


display16_to_4seg display16_to_4seg_inst(
   .bin(data_in),
   .seg0(seg0),  
   .seg1(seg1),  
   .seg2(seg2),  
   .seg3(seg3)   
);




  
endmodule
