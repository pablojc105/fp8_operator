module fp8_e4m3_adder_seg (
    input  logic rst_ni,  
    input  logic clk_i,  
    input  logic [7:0] a_i, 
    input  logic [7:0] b_i, 
    output logic [7:0] sum_o 
); 

    logic [3:0] exp_a;
    logic [3:0] exp_b;
    logic [2:0] man_a;
    logic [2:0] man_b;
    logic       sign_a;
    logic       sign_b;

    assign exp_a  = a_i[6:3];
    assign exp_b  = b_i[6:3];
    assign man_a  = a_i[2:0];
    assign man_b  = b_i[2:0];
    assign sign_a = a_i[7];
    assign sign_b = b_i[7];

    logic a_is_nan;
    logic b_is_nan;
    logic any_nan;

    // En E4M3, NaN es Exponente = 4'b1111 Y Mantisa = 3'b111
    assign a_is_nan = (exp_a == 4'b1111) && (man_a == 3'b111);
    assign b_is_nan = (exp_b == 4'b1111) && (man_b == 3'b111);
    assign any_nan  = a_is_nan || b_is_nan;


    logic [3:0] exp_a_eff, exp_b_eff;
    assign exp_a_eff = (exp_a == 4'b0000) ? 4'b0001 : exp_a;
    assign exp_b_eff = (exp_b == 4'b0000) ? 4'b0001 : exp_b;

    logic [3:0] exp_diff; 
    logic       exp_diff_sign;
    logic [3:0] a_ksa_0;
    logic [3:0] b_ksa_0;
    
    assign exp_diff_sign = (exp_a_eff >= exp_b_eff); 
    assign a_ksa_0       = exp_diff_sign ? exp_a_eff : exp_b_eff;
    assign b_ksa_0       = exp_diff_sign ? exp_b_eff : exp_a_eff;

    kogge_stone_subs_4b exp_diff_ksa_0_i (
        .a_i  (a_ksa_0),
        .b_i  (b_ksa_0),
        .sum_o(exp_diff),
        .c_o  ()
    ); 
    

    logic [7:0] ksa_8b_output;     
    
    
    logic bit_imp_a, bit_imp_b;
    logic is_sum;
    logic is_diff;

    logic sign_final;
    logic a_greater_than_b;
    logic zero_detection;

    always_comb begin
        sign_final = exp_diff_sign ? sign_a : sign_b;
        a_greater_than_b = exp_diff_sign;
        zero_detection = 0;
        if (exp_a_eff == exp_b_eff) begin
            a_greater_than_b = ({bit_imp_a, man_a} >= {bit_imp_b, man_b});
            sign_final = a_greater_than_b ? sign_a : sign_b;
        end
        if (a_i[6:0] == b_i[6:0] && a_i[7] != b_i[7]) begin
            sign_final = 1'b0;
            zero_detection = 1;
        end
    end


    assign bit_imp_a = (exp_a != 4'b0000);
    assign bit_imp_b = (exp_b != 4'b0000);
    assign is_diff = sign_a ^ sign_b;
    assign is_sum = ~is_diff;

    logic [7:0] man_x;
    logic [3:0] exp_x;
    logic [6:0] man_y;
    logic [7:0] man_y_shifted;
    logic       sticky;
    logic [6:0] man_z;
    logic       co_z;   

    assign man_x = a_greater_than_b ? {1'b0, bit_imp_a, man_a, 3'b000} : {1'b0, bit_imp_b, man_b, 3'b000};
    assign man_y = a_greater_than_b ? {bit_imp_b, man_b, 3'b000} : {bit_imp_a, man_a, 3'b000};
    
        
    assign exp_x = a_greater_than_b ? exp_a_eff : exp_b_eff;
    assign sticky = (exp_diff >= 4'd7) ? (man_y != 7'b0) : |(man_y & ((7'b1 << exp_diff) - 1'b1));

   // Se realiza el desplazamiento concatenando el sticky al LSB
    assign man_y_shifted = (exp_diff >= 4'd7) ? {7'd0, sticky} : 
                           ({1'b0, man_y} >> exp_diff) | {7'd0, sticky};


    kogge_stone_adder_8b ksa_mantisas_i ( 
        .a_i  (man_x),
        .b_i  (man_y_shifted),
        .op_i (is_diff),
        .sum_o(ksa_8b_output),
        .c_o  () 
    ); 

    logic [3:0] exp_x_reg;
    logic sign_final_reg;
    logic is_sum_reg;
    logic zero_detection_reg;
    logic any_nan_reg;
    logic both_subnormal_reg;
    logic [7:0] a_i_reg;
    logic [7:0] b_i_reg;

    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            man_z               = 7'b0;
            co_z                = 1'b0;
            exp_x_reg           = 4'b0;
            sign_final_reg      = 1'b0;
            is_sum_reg          = 1'b0;
            zero_detection_reg  = 1'b0;
            any_nan_reg         = 1'b0;
            both_subnormal_reg  = 1'b0;
            a_i_reg             = 8'b0;
            b_i_reg             = 8'b0;
        end else begin
            man_z               = ksa_8b_output[6:0];
            co_z                = ksa_8b_output[7];
            exp_x_reg           = exp_x;
            sign_final_reg      = sign_final;
            is_sum_reg          = is_sum;
            zero_detection_reg  = zero_detection;
            any_nan_reg         = any_nan;
            both_subnormal_reg  = (exp_a == 4'b0000) && (exp_b == 4'b0000);
            a_i_reg             = a_i;
            b_i_reg             = b_i;
        end
    end 


// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------


    logic [2:0] lshift_norm;
    logic [6:0] man_z_norm;
    logic [3:0] exp_z_norm;
    logic sat_flag;


    leading_one_detector_7b ld_one_det_i (
        .a_i(man_z),
        .pos_o(lshift_norm)
        );
    
    always_comb begin
        exp_z_norm = exp_x_reg;
        man_z_norm = man_z;

        if (is_sum_reg) begin
            if (co_z) begin
                // Overflow
                man_z_norm = {co_z, man_z[6:1]};
                exp_z_norm = exp_x_reg + 1'b1;
            end else if (both_subnormal_reg && !man_z[6]) begin
                exp_z_norm = 4'b0000;
            end
        end else begin
            if (zero_detection_reg || (man_z == 7'b0)) begin
                exp_z_norm = 4'b0000;
                man_z_norm = 7'b0000000;
            end else if (exp_x_reg > {1'b0 , lshift_norm}) begin
                // Caso normal
                man_z_norm = man_z << lshift_norm;
                exp_z_norm = exp_x_reg - lshift_norm;
            end else begin
                // Underflow
                man_z_norm = man_z << (exp_x_reg - 1'b1);
                exp_z_norm = 4'b0000;
            end
        end
    end



    logic       round_up;
    logic [3:0] man_to_round;
    logic [3:0] man_rounded;
    logic       overflow_round;
    
    // Una versión simplificada de redondeo al más cercano: si el bit G (bit 2) es 1, sumamos 1
    assign      round_up = man_z_norm[2] && (man_z_norm[0] || man_z_norm[1] || man_z_norm[3]);
    assign      man_to_round = man_z_norm[6:3]; // Extraemos los 4 bits operativos (implícito + fracción)

    // Sumamos 1 si corresponde. Al ser de 4 bits, usamos un pequeño sumador o lógica directa
    assign      {overflow_round, man_rounded} = man_to_round + {3'b000, round_up};
    assign sat_flag = (exp_x_reg == 4'b1111 && co_z) ||
                      (exp_z_norm == 4'b1111 &&
                       (overflow_round || man_rounded[2:0] == 3'b111));

    logic [3:0] exp_post_round;
    logic [2:0] man_post_round;

    always_comb begin
        if (overflow_round) begin
            // Si el redondeo desbordó, desplazamos a la derecha (el 1 de overflow pasa a ser el implícito)
            // y sumamos 1 al exponente que ya teníamos corregido por la normalización
            man_post_round = man_rounded[3:1]; // Desplazamiento implícito a la derecha
            exp_post_round = exp_z_norm + 1'b1;
        end else begin
            // Caso normal: nos quedamos con la mantisa redondeada (quitándole el bit implícito)
            man_post_round = man_rounded[2:0];
            exp_post_round = exp_z_norm;
        end
    end

    logic [7:0] result_pre_sat;
    assign result_pre_sat = {sign_final_reg, exp_post_round, man_post_round};
        
    always_comb begin
            if (!rst_ni) begin
                sum_o = 8'b0000000;
            end else if (any_nan_reg) begin
                sum_o = {1'b0, 4'b1111, 3'b111};
            end else if ((a_i_reg[6:0] == 7'b0) && (b_i_reg[6:0] == 7'b0)) begin
                sum_o = {a_i_reg[7] & b_i_reg[7], 7'b0};
            end else if (a_i_reg[6:0] == 7'b0) begin
                sum_o = b_i_reg;
            end else if (b_i_reg[6:0] == 7'b0) begin
                sum_o = a_i_reg;
            end else if (sat_flag) begin
                sum_o = {sign_final_reg, 4'b1111, 3'b110}; 
            end else begin
                sum_o = result_pre_sat;
            end
        end
endmodule
