module kogge_stone_subs_5b (
    input  logic [4:0] a_i, 
    input  logic [4:0] b_i, 
    output logic [4:0] sum_o,
    output logic       c_o
);

    // 1. Complemento a 2 fijo para realizar siempre la resta (a_i - b_i)
    logic [4:0] b_mux;
    logic       c_in;

    assign b_mux = ~b_i;
    assign c_in  = 1'b1;

    // 2. Pre-procesamiento (Nivel 0) - Generar (G) y Propagar (P) locales
    logic [4:0] p0, g0;
    assign p0 = a_i ^ b_mux;
    assign g0 = a_i & b_mux;

    // =========================================================================
    // 3. Árbol de Prefijos - Etapa 1 (Desplazamiento de 1 posición)
    // =========================================================================
    logic [4:0] p1, g1;
    
    // Bit 0 no tiene vecino a su derecha
    assign g1[0] = g0[0];
    assign p1[0] = p0[0];
    
    // Bits 1 al 4 se combinan con su vecino inmediato (i e i-1)
    assign g1[1] = g0[1] | (p0[1] & g0[0]);
    assign p1[1] = p0[1] & p0[0];
    
    assign g1[2] = g0[2] | (p0[2] & g0[1]);
    assign p1[2] = p0[2] & p0[1];
    
    assign g1[3] = g0[3] | (p0[3] & g0[2]);
    assign p1[3] = p0[3] & p0[2];

    assign g1[4] = g0[4] | (p0[4] & g0[3]);
    assign p1[4] = p0[4] & p0[3];

    // =========================================================================
    // 4. Árbol de Prefijos - Etapa 2 (Desplazamiento de 2 posiciones)
    // =========================================================================
    logic [4:0] p2, g2;
    
    // Bits 0 y 1 ya están completamente listos desde la etapa anterior
    assign g2[0] = g1[0];
    assign p2[0] = p1[0];
    assign g2[1] = g1[1];
    assign p2[1] = p1[1];
    
    // Bits 2, 3 y 4 se combinan con las señales de hace 2 posiciones (i e i-2)
    assign g2[2] = g1[2] | (p1[2] & g1[0]);
    assign p2[2] = p1[2] & p1[0];
    
    assign g2[3] = g1[3] | (p1[3] & g1[1]);
    assign p2[3] = p1[3] & p1[1];

    assign g2[4] = g1[4] | (p1[4] & g1[2]);
    assign p2[4] = p1[4] & p1[2];

    // =========================================================================
    // 5. Árbol de Prefijos - Etapa 3 (Desplazamiento de 4 posiciones)
    // =========================================================================
    logic [4:0] p3, g3;
    
    // Bits 0, 1, 2 y 3 ya están listos (no alcanzan un desplazamiento de 4)
    assign g3[3:0] = g2[3:0];
    assign p3[3:0] = p2[3:0];
    
    // El bit 4 es el único que se combina con el nodo de hace 4 posiciones (i e i-4)
    assign g3[4] = g2[4] | (p2[4] & g2[0]);
    assign p3[4] = p2[4] & p2[0];

    // =========================================================================
    // 6. Generación de Acarreos Finales (Carries)
    // =========================================================================
    logic [4:0] c;
    assign c[0] = c_in;
    assign c[1] = g3[0] | (p3[0] & c_in);
    assign c[2] = g3[1] | (p3[1] & c_in);
    assign c[3] = g3[2] | (p3[2] & c_in);
    assign c[4] = g3[3] | (p3[3] & c_in);
    
    // Carry out final del bloque (proveniente del bit más significativo)
    assign c_o  = g3[4] | (p3[4] & c_in);

    // =========================================================================
    // 7. Cálculo de la Suma Final
    // =========================================================================
    assign sum_o = p0 ^ c;

endmodule