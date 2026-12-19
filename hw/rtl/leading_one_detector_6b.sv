module leading_one_detector_6b (
    input  logic [5:0] a_i, 
    output logic [2:0] pos_o
);

always_comb begin
    casez (a_i)
        6'b1????? : pos_o = 3'd0;
        6'b01???? : pos_o = 3'd1;
        6'b001??? : pos_o = 3'd2;
        6'b0001?? : pos_o = 3'd3;
        6'b00001? : pos_o = 3'd4;
//        6'b000001 : pos_o = 3'd5;
        default    : pos_o = 3'd0;
    endcase
end

endmodule