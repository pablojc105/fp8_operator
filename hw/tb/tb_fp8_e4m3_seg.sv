/* verilator coverage_off */
module tb_fp8_e4m3_seg(
  input logic rst_ni,
  input logic clk_i,
  output logic done_o
);

logic [7:0] op_a;
logic [7:0] op_b;
logic [7:0] result;

/*
logic [7:0] stack_a [8] = '{8'h3c, 8'h3c, 8'hbc, 8'h73, 8'h02, 8'h7b, 8'h7f, 8'h00};
logic [7:0] stack_b [8] = '{8'h3c, 8'hbc, 8'hbc, 8'h73, 8'h01, 8'h40, 8'h3c, 8'h00};
logic [7:0] expected_results [8] = '{8'h44, 8'h00, 8'hc4, 8'h78, 8'h03, 8'h7F, 8'h7F, 8'h00};
*/
//`define DISPLAY_ARRAYS

string firmware_path;
localparam ARRAY_SIZE = 65536;

logic [7:0] shadow_mem [3*ARRAY_SIZE];
logic [7:0] stack_a [ARRAY_SIZE];
logic [7:0] stack_b [ARRAY_SIZE];
logic [7:0] expected_results [ARRAY_SIZE];

logic [16:0] count;
logic [16:0] test_count;

  initial begin
    test_count = 17'd65536;
    if ($value$plusargs("NUM_TESTS=%d", test_count)) begin
      if (test_count == 17'd0 || test_count > 17'd65536) begin
        $fatal(1, "[TB] NUM_TESTS must be between 1 and 65536");
      end
    end
    
    // Initialize the memory image
    for (int i = 0; i < 3*ARRAY_SIZE; i++) begin
      shadow_mem[i] = 8'h0;
    end

    // 2. Check whether FuseSoC or Make passed a hex file
    if ($value$plusargs("FIRMWARE_PATH=%s", firmware_path)) begin

      $display("\n[TB] Loading firmware from: %s", firmware_path);

      $display("\n=========================================================================");
      $display("                         MEMORY INITIALIZATION");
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
        if (count < test_count) begin
            op_a = stack_a[count[15:0]];
            op_b = stack_b[count[15:0]];
            count = count + 17'd1;
        end else done_o = 1;
    end else begin
        op_a = 8'b10000000;
        op_b = 8'b10000000;
        count = 0;
    end
end
/* verilator coverage_on */
fp8_e4m3_adder_seg dut (
    .clk_i(clk_i),
    .rst_ni(rst_ni),
    .a_i(op_a),
    .b_i(op_b),
    .sum_o(result)
); 
/* verilator coverage_off */

always_ff @(posedge clk_i) begin //Comprobador de resultados
    if (rst_ni && (count > 17'd1 || (done_o && count != 17'd0))) begin
        if (result == expected_results[done_o ? count[15:0]-16'd1 : count[15:0]-16'd2]) begin
            $display("[OK]    Ciclo %0d: Input %h || %h ; Output %h", count, stack_a[done_o ? count[15:0]-16'd1 : count[15:0]-16'd2], stack_b[done_o ? count[15:0]-16'd1 : count[15:0]-16'd2], result);
        end else begin 
            //$display("[ERROR] Caso %0d: %h + %h. Resultado: %h, se esperaba %h", count, op_a, op_b, result, expected_results[count-2]);
            $display("[ERROR] Ciclo %0d: Input %h || %h ; Output %h - Expected %h", count, stack_a[done_o ? count[15:0]-16'd1 : count[15:0]-16'd2], stack_b[done_o ? count[15:0]-16'd1 : count[15:0]-16'd2], result, expected_results[done_o ? count[15:0]-16'd1 : count[15:0]-16'd2]);
        end
    end
end

endmodule