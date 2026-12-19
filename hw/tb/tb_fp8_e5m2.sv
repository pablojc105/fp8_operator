/* verilator coverage_off */
module tb_fp8_e5m2(
  input logic rst_ni,
  input logic clk_i,
  output logic done_o
);

logic [7:0] op_a;
logic [7:0] op_b;
logic [7:0] result;



string firmware_path;
localparam ARRAY_SIZE = 1024;
localparam MAX_COUNT = 1023;

logic [7:0] shadow_mem [3*ARRAY_SIZE];
logic [7:0] stack_a [ARRAY_SIZE];
logic [7:0] stack_b [ARRAY_SIZE];
logic [7:0] expected_results [ARRAY_SIZE];

logic [$clog2(ARRAY_SIZE)-1:0] count;

initial begin
    
    // Initialize the memory image
    for (int i = 0; i < 3*ARRAY_SIZE; i++) begin
      shadow_mem[i] = 8'h0;
    end

    // 2. Check whether FuseSoC or Make passed a hex file
    if ($value$plusargs("FIRMWARE_PATH=%s", firmware_path)) begin

      $display("\n[TB] Loading firmware from: %s", firmware_path);

      $display("\n=========================================================================");
      $display("              COMBINATIONAL FP8 ADDER E5M2 MEMORY INITIALIZATION");
      $display("=========================================================================\n");

      $readmemh(firmware_path, shadow_mem);

      for (int i = 0; i <= (3*ARRAY_SIZE-3); i+=3) begin
        stack_a[i/3] = shadow_mem[i]; 
        stack_b[i/3] = shadow_mem[i+1]; 
        expected_results[i/3] = shadow_mem[i+2]; 
      `ifdef DISPLAY_ARRAYS
        $display("[CASE %0d] OPA = %h OPB = %h RES = %h", i/3, shadow_mem[i], shadow_mem[i+1], shadow_mem[i+2]);
      `endif

      end
      $display("\n[TB] Carga de memoria completada");
    end else begin
      $display("[TB] WARNING: No FIRMWARE_PATH provided, starting empty");
    end
end


always_ff @(posedge clk_i or negedge rst_ni) begin //FSM alimentador del DUT
    done_o = 0;
    if (rst_ni) begin
        op_a = stack_a[count];
        op_b = stack_b[count];
        if (count == MAX_COUNT) begin 
            count  = 0;
            done_o = 1;
        end else count = count + 1;
    end else begin
        op_a = 8'h00;
        op_b = 8'h00;
        count = 0;
    end
end
/* verilator coverage_on */
fp8_e5m2_adder dut (
    .rst_ni(rst_ni),
    .a_i(op_a),
    .b_i(op_b),
    .sum_o(result)
); 
/* verilator coverage_off */
always_ff @(posedge clk_i) begin //Comprobador de resultados
    if (rst_ni && count != 0) begin
        //$display("\n Overflow: %d", dut.co_z);
        if (result == expected_results[count-1]) begin
            $display("[OK] Caso %0d: %h + %h = %h", count, op_a, op_b, result);
        end else begin 
            $display("[ERROR] Caso %0d: %h + %h. Resultado: %h, se esperaba %h", count, op_a, op_b, result, expected_results[count-1]);
        end
    end
end

endmodule
