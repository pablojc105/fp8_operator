module kogge_stone_subs_4b (
    input  logic [3:0] a_i, 
    input  logic [3:0] b_i, 
    output logic [3:0] sum_o,
    output logic       c_o
);

    logic [3:0] b_mux;
    logic       c_in;

    assign b_mux = ~b_i;
    assign c_in  = 1'b1;
    logic [3:0] p0, g0;
    assign p0 = a_i ^ b_mux;
    assign g0 = a_i & b_mux;

    logic [3:0] p1, g1;
    
    assign g1[0] = g0[0];
    assign p1[0] = p0[0];
    
    assign g1[1] = g0[1] | (p0[1] & g0[0]);
    assign p1[1] = p0[1] & p0[0];
    
    assign g1[2] = g0[2] | (p0[2] & g0[1]);
    assign p1[2] = p0[2] & p0[1];
    
    assign g1[3] = g0[3] | (p0[3] & g0[2]);
    assign p1[3] = p0[3] & p0[2];

    logic [3:0] p2, g2;
    
    assign g2[0] = g1[0];
    assign p2[0] = p1[0];
    assign g2[1] = g1[1];
    assign p2[1] = p1[1];
    
    assign g2[2] = g1[2] | (p1[2] & g1[0]);
    assign p2[2] = p1[2] & p1[0];
    
    assign g2[3] = g1[3] | (p1[3] & g1[1]);
    assign p2[3] = p1[3] & p1[1];

    logic [3:0] c;
    assign c[0] = c_in;
    assign c[1] = g2[0] | (p2[0] & c_in);
    assign c[2] = g2[1] | (p2[1] & c_in);
    assign c[3] = g2[2] | (p2[2] & c_in);
    
    assign c_o  = g2[3] | (p2[3] & c_in);

    assign sum_o = p0 ^ c;

endmodule