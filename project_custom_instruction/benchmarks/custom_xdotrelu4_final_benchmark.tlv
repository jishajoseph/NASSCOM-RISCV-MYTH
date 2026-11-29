\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])
\SV
   m4_makerchip_module
\TLV
   // Custom RISC-V Instruction: XDOTRELU4
   // Final Performance Benchmark
   // Four signed INT8 products + summation + ReLU
   // 4 initialization + 1 computation instruction

   // Initialize packed activations
   // x11 = 0x05FC0302
   m4_asm(LUI, r11, 00000101111111000000)
   m4_asm(ADDI, r11, r11, 001100000010)

   // Initialize packed weights
   // x12 = 0x04030201
   m4_asm(LUI, r12, 00000100000000110000)
   m4_asm(ADDI, r12, r12, 001000000001)

   // Custom instruction placeholder
   m4_asm(ADD, r0, r0, r0)

   // Final NOP
   m4_asm(ADD, r0, r0, r0)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         // Reset
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'd0 :
                     (>>1$pc == 32'd20) ? 32'd20 :
                     >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         // Insert manually encoded custom instruction
         // XDOTRELU4 x10, x11, x12
         $instr[31:0] =
            ($pc == 32'd16) ? 32'h00C5850B :
            $imem_rd_data[31:0];

         // Instruction Fields
         $opcode[6:0] = $instr[6:0];
         $rd[4:0] = $instr[11:7];
         $funct3[2:0] = $instr[14:12];
         $rs1[4:0] = $instr[19:15];
         $rs2[4:0] = $instr[24:20];
         $funct7[6:0] = $instr[31:25];

         // Standard Instruction Decoder
         $is_r_instr = ($opcode == 7'b0110011);
         $is_i_instr = ($opcode == 7'b0010011);

         // ADD Decoder
         $is_add = $is_r_instr &&
                   ($funct3 == 3'b000) &&
                   ($funct7 == 7'b0000000);

         // ADDI Decoder
         $is_addi = $is_i_instr &&
                    ($funct3 == 3'b000);

         // LUI Decoder
         $is_lui = ($opcode == 7'b0110111);

         // CUSTOM INSTRUCTION DECODER
         $is_xdotrelu4 =
            ($opcode == 7'b0001011) &&
            ($funct3 == 3'b000) &&
            ($funct7 == 7'b0000000);

         // Immediate Generation
         $imm[31:0] =
            {{21{$instr[31]}}, $instr[30:20]};

         // LUI Immediate Generation
         $lui_result[31:0] =
            {$instr[31:12], 12'b0};

         // Register File Read
         $rf_rd_en1 = !$reset &&
            ($is_add || $is_addi || $is_xdotrelu4);

         $rf_rd_en2 = !$reset &&
            ($is_add || $is_xdotrelu4);

         $rf_rd_index1[4:0] = $rs1;
         $rf_rd_index2[4:0] = $rs2;

         $src1_value[31:0] = $rf_rd_data1;
         $src2_value[31:0] = $rf_rd_data2;

         // CUSTOM EXECUTION UNIT

         // Unpack four INT8 activations
         $a0[7:0] = $src1_value[7:0];
         $a1[7:0] = $src1_value[15:8];
         $a2[7:0] = $src1_value[23:16];
         $a3[7:0] = $src1_value[31:24];

         // Unpack four INT8 weights
         $w0[7:0] = $src2_value[7:0];
         $w1[7:0] = $src2_value[15:8];
         $w2[7:0] = $src2_value[23:16];
         $w3[7:0] = $src2_value[31:24];

         // Sign-extend activations to 16 bits
         $sa0[15:0] = {{8{$a0[7]}}, $a0};
         $sa1[15:0] = {{8{$a1[7]}}, $a1};
         $sa2[15:0] = {{8{$a2[7]}}, $a2};
         $sa3[15:0] = {{8{$a3[7]}}, $a3};

         // Sign-extend weights to 16 bits
         $sw0[15:0] = {{8{$w0[7]}}, $w0};
         $sw1[15:0] = {{8{$w1[7]}}, $w1};
         $sw2[15:0] = {{8{$w2[7]}}, $w2};
         $sw3[15:0] = {{8{$w3[7]}}, $w3};

         // Four parallel multiplications
         $p0[15:0] = $sa0 * $sw0;
         $p1[15:0] = $sa1 * $sw1;
         $p2[15:0] = $sa2 * $sw2;
         $p3[15:0] = $sa3 * $sw3;

         // Sign-extend products to 32 bits
         $sp0[31:0] = {{16{$p0[15]}}, $p0};
         $sp1[31:0] = {{16{$p1[15]}}, $p1};
         $sp2[31:0] = {{16{$p2[15]}}, $p2};
         $sp3[31:0] = {{16{$p3[15]}}, $p3};

         // Adder Tree
         $sum01[31:0] = $sp0 + $sp1;
         $sum23[31:0] = $sp2 + $sp3;

         // Final Dot Product
         $dot_sum[31:0] = $sum01 + $sum23;

         // ReLU Activation
         $relu_result[31:0] =
            $dot_sum[31] ? 32'd0 : $dot_sum;

         // Execution Result Selection
         $result[31:0] =
            $is_add ? $src1_value + $src2_value :
            $is_addi ? $src1_value + $imm :
            $is_lui ? $lui_result :
            $is_xdotrelu4 ? $relu_result :
            32'd0;

         // Register Writeback
         $rf_wr_en = !$reset &&
            ($is_add || $is_addi ||
             $is_lui || $is_xdotrelu4) &&
            ($rd != 5'd0);

         $rf_wr_index[4:0] = $rd;
         $rf_wr_data[31:0] = $result;

         // PERFORMANCE COUNTERS

         // Total active execution cycles
         // Excludes reset and final NOP
         $total_cycles[31:0] =
            $reset ? 32'd0 :
            >>1$total_cycles +
            (($pc < 32'd20) ? 32'd1 : 32'd0);

         // Computation cycles only
         // Excludes operand initialization
         $compute_cycles[31:0] =
            $reset ? 32'd0 :
            >>1$compute_cycles +
            ((($pc >= 32'd16) &&
              ($pc < 32'd20)) ? 32'd1 : 32'd0);

         // Count recognized instructions
         $instruction_count[31:0] =
            $reset ? 32'd0 :
            >>1$instruction_count +
            ((($pc < 32'd20) &&
              ($is_add || $is_addi ||
               $is_lui || $is_xdotrelu4))
               ? 32'd1 : 32'd0);

         // Self-checking Testbench
         *passed = !$reset &&
                   ($pc == 32'd20) &&
                   ($total_cycles == 32'd5) &&
                   ($compute_cycles == 32'd1) &&
                   ($instruction_count == 32'd5) &&
                   (|cpu/xreg[11]>>5$value == 32'h05FC0302) &&
                   (|cpu/xreg[12]>>5$value == 32'h04030201) &&
                   (|cpu/xreg[10]>>5$value == 32'd16);

   *failed = 1'b0;

   |cpu
      m4+imem(@0)
      m4+rf(@0, @0)

   m4+cpu_viz(@4)

\SV
   endmodule
