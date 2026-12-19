module leading_one_detector_7b (
    input  logic [6:0] a_i, 
    output logic [2:0] pos_o
);

always_comb begin
    casez (a_i)
        7'b1?????? : pos_o = 3'd0;
        7'b01????? : pos_o = 3'd1;
        7'b001???? : pos_o = 3'd2;
        7'b0001??? : pos_o = 3'd3;
        7'b00001?? : pos_o = 3'd4;
        7'b000001? : pos_o = 3'd5;
//        7'b0000001 : pos_o = 3'd6;
        default    : pos_o = 3'd0;
    endcase
end

endmodule