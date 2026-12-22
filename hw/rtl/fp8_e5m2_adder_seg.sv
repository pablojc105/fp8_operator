module fp8_e5m2_adder_seg (
    input  logic       clk_i,   
    input  logic       rst_ni,   
    input  logic [7:0] a_i, 
    input  logic [7:0] b_i, 
    output logic [7:0] sum_o 
); 

    // --- Extracción de campos FP8 E5M2 ---
    logic [4:0] exp_a;
    logic [4:0] exp_b;
    logic [1:0] man_a;
    logic [1:0] man_b;
    logic       sign_a;
    logic       sign_b;

    assign exp_a  = a_i[6:2];
    assign exp_b  = b_i[6:2];
    assign man_a  = a_i[1:0];
    assign man_b  = b_i[1:0];
    assign sign_a = a_i[7];
    assign sign_b = b_i[7];

    // --- Detección de Infinito y NaN ---
    logic a_is_nan, b_is_nan, any_nan;
    logic a_is_inf, b_is_inf, any_inf;
    logic inf_error;
    logic is_diff;

    assign a_is_nan = (exp_a == 5'b11111) && (man_a != 2'b00);
    assign b_is_nan = (exp_b == 5'b11111) && (man_b != 2'b00);
    assign any_nan  = a_is_nan || b_is_nan || inf_error;

    assign a_is_inf = (exp_a == 5'b11111) && (man_a == 2'b00);
    assign b_is_inf = (exp_b == 5'b11111) && (man_b == 2'b00);
    assign inf_error = a_is_inf && b_is_inf && is_diff;
    assign any_inf  = a_is_inf || b_is_inf;

    // --- Exponentes efectivos (Manejo de subnormales) ---
    logic [4:0] exp_a_eff, exp_b_eff;
    assign exp_a_eff = (exp_a == 5'b00000) ? 5'b00001 : exp_a;
    assign exp_b_eff = (exp_b == 5'b00000) ? 5'b00001 : exp_b;

    // --- Alineación de exponentes ---
    logic [4:0] exp_diff; 
    logic       exp_diff_sign;
    logic [4:0] a_ksa_0;
    logic [4:0] b_ksa_0;
    
    assign exp_diff_sign = (exp_a_eff > exp_b_eff); 
    assign a_ksa_0       = exp_diff_sign ? exp_a_eff : exp_b_eff;
    assign b_ksa_0       = exp_diff_sign ? exp_b_eff : exp_a_eff;

    // Restador de exponentes ajustado a 5 bits
    kogge_stone_subs_5b exp_diff_ksa_0_i (
        .a_i  (a_ksa_0),
        .b_i  (b_ksa_0),
        .sum_o(exp_diff),
        .c_o  ()
    );      
    
    logic bit_imp_a, bit_imp_b;
    logic is_sum;

    logic sign_final;
    logic a_greater_than_b;
    logic zero_detection;

    always_comb begin
        sign_final = exp_diff_sign ? sign_a : sign_b;
        a_greater_than_b = exp_diff_sign;
        zero_detection = 1'b0;
        
        if (exp_a_eff == exp_b_eff) begin
            a_greater_than_b = ({bit_imp_a, man_a} >= {bit_imp_b, man_b});
            sign_final = a_greater_than_b ? sign_a : sign_b;
        end
        if (a_i[6:0] == b_i[6:0] && a_i[7] != b_i[7]) begin
            sign_final = 1'b0;
            zero_detection = 1'b1;
        end
    end

    // --- Preparación de Mantisas para Alineación y Suma ---
    logic [6:0] man_x;
    logic [4:0] exp_x;
    logic [5:0] man_y;
    logic [6:0] man_y_shifted;
    logic [7:0] ksa_8b_output;
    logic [5:0] man_z;
    logic       co_z;  
    logic       sticky;

    assign bit_imp_a = (exp_a != 5'b00000);
    assign bit_imp_b = (exp_b != 5'b00000);
    assign is_diff   = sign_a ^ sign_b;
    assign is_sum    = ~is_diff;

    // Con E5M2 (2 bits de fracción), la mantisa alineada a 8 bits usa padding de 3 bits a la derecha
    assign man_x = a_greater_than_b ? {1'b0, bit_imp_a, man_a, 3'b000} : {1'b0, bit_imp_b, man_b, 3'b000};
    assign man_y = a_greater_than_b ? {bit_imp_b, man_b, 3'b000}       : {bit_imp_a, man_a, 3'b000};
    
    assign exp_x = a_greater_than_b ? exp_a_eff : exp_b_eff;
    assign sticky = (exp_diff >= 5'd6) ? (man_y != 6'b0) : |(man_y & ((6'b1 << exp_diff) - 1'b1));

    // Desplazamiento de mantisa menor
    assign man_y_shifted = (exp_diff >= 5'd6) ? {6'd0, sticky} : 
                            ({1'b0, man_y} >> exp_diff) | {6'd0, sticky};

    // --- Suma/Resta Combinacional con KSA de 8 bits ---
    kogge_stone_adder_8b ksa_mantisas_i (
        .a_i  ({1'b0, man_x}),
        .b_i  ({1'b0, man_y_shifted}),
        .op_i (is_diff),
        .sum_o(ksa_8b_output),
        .c_o  () 
    ); 

// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------------------



    logic [4:0] exp_x_reg;
    logic sign_final_reg;
    logic is_sum_reg;
    logic zero_detection_reg;
    logic any_nan_reg;
    logic both_subnormal_reg;
    logic [7:0] a_i_reg;
    logic [7:0] b_i_reg;
    logic a_is_inf_reg;
    logic b_is_inf_reg;


    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            man_z               = 6'b0;
            co_z                = 1'b0;
            exp_x_reg           = 5'b0;
            sign_final_reg      = 1'b0;
            is_sum_reg          = 1'b0;
            zero_detection_reg  = 1'b0;
            any_nan_reg         = 1'b0;
            both_subnormal_reg  = 1'b0;
            zero_detection_reg  = 1'b0;
            any_nan_reg         = 1'b0;
            a_i_reg             = 8'b0;
            b_i_reg             = 8'b0;
            a_is_inf_reg        = 1'b0;
            b_is_inf_reg        = 1'b0;
        end else begin
            man_z               = ksa_8b_output[5:0];
            co_z                = ksa_8b_output[6];
            exp_x_reg           = exp_x;
            sign_final_reg      = sign_final;
            is_sum_reg          = is_sum;
            zero_detection_reg  = zero_detection;
            any_nan_reg         = any_nan;
            both_subnormal_reg  = (exp_a == 5'b00000) && (exp_b == 5'b00000);
            a_i_reg             = a_i;
            b_i_reg             = b_i;
            a_is_inf_reg        = a_is_inf;
            b_is_inf_reg        = b_is_inf;
        end
    end 

    
    // --- Normalización ---
    logic [2:0] lshift_norm;
    logic [5:0] man_z_norm;
    logic [4:0] exp_z_norm;

    leading_one_detector_6b ld_one_det_i (
        .a_i  (man_z),
        .pos_o(lshift_norm)
    );
    
    always_comb begin
        exp_z_norm = exp_x_reg;
        man_z_norm = man_z;

        if (is_sum_reg) begin
            if (co_z) begin
                // Overflow en la mantisa
                man_z_norm = {co_z, man_z[5:1]};
                exp_z_norm = exp_x_reg + 1'b1;
            end else if (both_subnormal_reg && !man_z[5]) begin
                exp_z_norm = 5'b00000;
            end
        end else begin
            if (zero_detection_reg || (man_z == 6'd0)) begin
                exp_z_norm = 5'b00000;
                man_z_norm = 6'b000000;
            end else if (exp_x_reg > {2'b00, lshift_norm}) begin
                // Caso normal
                man_z_norm = man_z << lshift_norm;
                exp_z_norm = exp_x_reg - {2'b00, lshift_norm};
            end else begin
                // Underflow / Resultado Subnormal
                man_z_norm = man_z << (exp_x_reg - 1'b1);
                exp_z_norm = 5'b00000;
            end
        end
    end

    // --- Redondeo (Ties to Even) ---
    logic       round_up;
    logic [2:0] man_to_round;
    logic [2:0] man_rounded;
    logic       overflow_round;

    // En E5M2, con bit implícito + 2 bits de mantisa, tomamos man_z_norm[6:4]
    assign round_up = man_z_norm[2] && (man_z_norm[0] || man_z_norm[1] || man_z_norm[3]);
    assign man_to_round = man_z_norm[5:3]; 

    assign {overflow_round, man_rounded} = man_to_round + {2'b00, round_up}; 

    logic [4:0] exp_post_round;
    logic [1:0] man_post_round;

    always_comb begin
        if (overflow_round) begin
            man_post_round = man_rounded[2:1];
            exp_post_round = exp_z_norm + 1'b1;
        end else begin
            man_post_round = man_rounded[1:0];
            exp_post_round = exp_z_norm;
        end
    end

    // --- Ensamblado final y Casos Especiales (IEEE 754) ---
    logic [7:0] result_pre_sat;
    assign result_pre_sat = {sign_final_reg, exp_post_round, man_post_round};
        
    always_comb begin
        if (!rst_ni) begin
            sum_o = 8'b00000000;
        end else if (any_nan_reg) begin
            // NaN Canónico en E5M2 (0x7E)
            sum_o = {1'b0, 5'b11111, 2'b01};
        end else if ((a_i_reg[6:0] == 7'b0) && (b_i_reg[6:0] == 7'b0)) begin
            sum_o = {a_i_reg[7] & b_i_reg[7], 7'b0};
        end else if (a_is_inf_reg) begin
            sum_o = a_i_reg;
        end else if (b_is_inf_reg) begin
            sum_o = b_i_reg;
        end else if (a_i_reg[6:0] == 7'b0) begin
            sum_o = b_i_reg;
        end else if (b_i_reg[6:0] == 7'b0) begin
            sum_o = a_i_reg;
        // Desborde a Infinito (E=31)
        end else if (exp_post_round >= 5'b11111) begin
            sum_o = {sign_final_reg, 5'b11111, 2'b00}; 
        end else begin
            sum_o = result_pre_sat;
        end
    end

endmodule
