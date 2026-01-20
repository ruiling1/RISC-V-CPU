module display16_to_4seg (
    input  logic [15:0] bin,
    output logic [6:0] seg0,  // 
    output logic [6:0] seg1,  // 
    output logic [6:0] seg2,  // 
    output logic [6:0] seg3   // 
);
    logic [3:0] hex0, hex1, hex2, hex3;

    // bin → BCD
    bin16_to_hex4 u_conv (
        .bin (bin),
        .hex3(hex3),
        .hex2(hex2),
        .hex1(hex1),
        .hex0(hex0)
    );

    bcd27s u0 (.bcd(hex0), .seg(seg0));
    bcd27s u1 (.bcd(hex1), .seg(seg1));
    bcd27s u2 (.bcd(hex2), .seg(seg2));
    bcd27s u3 (.bcd(hex3), .seg(seg3));
endmodule
