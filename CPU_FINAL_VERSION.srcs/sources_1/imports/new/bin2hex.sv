module bin16_to_hex4 (
    input  logic [15:0] bin,
    output logic [3:0]  hex3,  
    output logic [3:0]  hex2,
    output logic [3:0]  hex1,
    output logic [3:0]  hex0   
);
    always_comb begin
        hex3 = bin[15:12];  
        hex2 = bin[11:8];   
        hex1 = bin[7:4];    
        hex0 = bin[3:0];    
    end
endmodule