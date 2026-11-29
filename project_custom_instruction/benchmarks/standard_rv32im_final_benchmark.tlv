\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])
\SV
   m4_makerchip_module
\TLV
   // Standard RV32IM Performance Benchmark
   // Four signed INT8 products + summation + ReLU
   // 4 initialization + 24 computation instructions

   // Initialize packed activations
   m4_asm(LUI, r11, 00000101111111000000)
   m4_asm(ADDI, r11, r11, 001100000010)

   // Initialize packed weights
   m4_asm(LUI, r12, 00000100000000110000)
   m4_asm(ADDI, r12, r12, 001000000001)

   // Activation extraction: 7 placeholders
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)

   // Weight extraction: 7 placeholders
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)

   // Multiplication: 4 placeholders
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)

   // Accumulation: 3 placeholders
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)

   // ReLU: 3 placeholders
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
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
                     (>>1$pc == 32'd112) ? 32'd112 :
                     >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         // Manually encoded standard instructions
         $instr[31:0] =

            // Extract a0 into x5
            ($pc == 32'd16) ? 32'h01859293 :
            ($pc == 32'd20) ? 32'h4182D293 :

            // Extract a1 into x6
            ($pc == 32'd24) ? 32'h01059313 :
            ($pc == 32'd28) ? 32'h41835313 :

            // Extract a2 into x7
            ($pc == 32'd32) ? 32'h00859393 :
            ($pc == 32'd36) ? 32'h4183D393 :

            // Extract a3 into x8
            ($pc == 32'd40) ? 32'h4185D413 :

            // Extract w0 into x13
            ($pc == 32'd44) ? 32'h01861693 :
            ($pc == 32'd48) ? 32'h4186D693 :

            // Extract w1 into x14
            ($pc == 32'd52) ? 32'h01061713 :
            ($pc == 32'd56) ? 32'h41875713 :

            // Extract w2 into x15
            ($pc == 32'd60) ? 32'h00861793 :
            ($pc == 32'd64) ? 32'h4187D793 :

            // Extract w3 into x16
            ($pc == 32'd68) ? 32'h41865813 :

            // Four multiplication instructions
            ($pc == 32'd72) ? 32'h02D288B3 :
            ($pc == 32'd76) ? 32'h02E30933 :
            ($pc == 32'd80) ? 32'h02F389B3 :
            ($pc == 32'd84) ? 32'h03040A33 :

            // Three addition instructions
            ($pc == 32'd88) ? 32'h01288AB3 :
            ($pc == 32'd92) ? 32'h01498B33 :
            ($pc == 32'd96) ? 32'h016A8BB3 :

            // ReLU using SRAI, XORI and AND
            ($pc == 32'd100) ? 32'h41FBDC13 :
            ($pc == 32'd104) ? 32'hFFFC4C13 :
            ($pc == 32'd108) ? 32'h018BF533 :

            $imem_rd_data[31:0];

         // Instruction Fields
         $opcode[6:0] = $instr[6:0];
         $rd[4:0] = $instr[11:7];
         $funct3[2:0] = $instr[14:12];
         $rs1[4:0] = $instr[19:15];
         $rs2[4:0] = $instr[24:20];
         $funct7[6:0] = $instr[31:25];

         $shamt[4:0] = $instr[24:20];

         // Instruction Decoder
         $is_r_instr = ($opcode == 7'b0110011);
         $is_i_instr = ($opcode == 7'b0010011);

         $is_add = $is_r_instr &&
                   ($funct3 == 3'b000) &&
                   ($funct7 == 7'b0000000);

         $is_addi = $is_i_instr &&
                    ($funct3 == 3'b000);

         $is_lui = ($opcode == 7'b0110111);

         $is_slli = $is_i_instr &&
                    ($funct3 == 3'b001) &&
                    ($funct7 == 7'b0000000);

         $is_srai = $is_i_instr &&
                    ($funct3 == 3'b101) &&
                    ($funct7 == 7'b0100000);

         $is_mul = $is_r_instr &&
                   ($funct3 == 3'b000) &&
                   ($funct7 == 7'b0000001);

         $is_xori = $is_i_instr &&
                    ($funct3 == 3'b100);

         $is_and = $is_r_instr &&
                   ($funct3 == 3'b111) &&
                   ($funct7 == 7'b0000000);

         // Immediate Generation
         $imm[31:0] =
            {{21{$instr[31]}}, $instr[30:20]};

         $lui_result[31:0] =
            {$instr[31:12], 12'b0};

         // Register File Read
         $rf_rd_en1 = !$reset &&
            ($is_add || $is_addi ||
             $is_slli || $is_srai ||
             $is_mul || $is_xori || $is_and);

         $rf_rd_en2 = !$reset &&
            ($is_add || $is_mul || $is_and);

         $rf_rd_index1[4:0] = $rs1;
         $rf_rd_index2[4:0] = $rs2;

         $src1_value[31:0] = $rf_rd_data1;
         $src2_value[31:0] = $rf_rd_data2;

         // SLLI Execution
         $slli_result[31:0] =
            $src1_value << $shamt;

         // SRAI Execution
         $sign_extended[63:0] =
            {{32{$src1_value[31]}}, $src1_value};

         $shifted[63:0] =
            $sign_extended >> $shamt;

         $srai_result[31:0] =
            $shifted[31:0];

         // MUL Execution
         $mul_result[31:0] =
            $src1_value * $src2_value;

         // XORI Execution
         $xori_result[31:0] =
            $src1_value ^ $imm;

         // AND Execution
         $and_result[31:0] =
            $src1_value & $src2_value;

         // Execution Result Selection
         $result[31:0] =
            $is_add ? $src1_value + $src2_value :
            $is_addi ? $src1_value + $imm :
            $is_lui ? $lui_result :
            $is_slli ? $slli_result :
            $is_srai ? $srai_result :
            $is_mul ? $mul_result :
            $is_xori ? $xori_result :
            $is_and ? $and_result :
            32'd0;

         // Register Writeback
         $rf_wr_en = !$reset &&
            ($is_add || $is_addi || $is_lui ||
             $is_slli || $is_srai || $is_mul ||
             $is_xori || $is_and) &&
            ($rd != 5'd0);

         $rf_wr_index[4:0] = $rd;
         $rf_wr_data[31:0] = $result;

         // PERFORMANCE COUNTERS

         // Total active cycles
         // Excludes reset and final NOP
         $total_cycles[31:0] =
            $reset ? 32'd0 :
            >>1$total_cycles +
            (($pc < 32'd112) ? 32'd1 : 32'd0);

         // Computation cycles
         // Excludes initialization and final NOP
         $compute_cycles[31:0] =
            $reset ? 32'd0 :
            >>1$compute_cycles +
            ((($pc >= 32'd16) &&
              ($pc < 32'd112)) ? 32'd1 : 32'd0);

         // Count recognized instructions
         $instruction_count[31:0] =
            $reset ? 32'd0 :
            >>1$instruction_count +
            ((($pc < 32'd112) &&
              ($is_add || $is_addi || $is_lui ||
               $is_slli || $is_srai || $is_mul ||
               $is_xori || $is_and))
               ? 32'd1 : 32'd0);

         // Self-checking Testbench
         *passed = !$reset &&
                   ($pc == 32'd112) &&
                   ($total_cycles == 32'd28) &&
                   ($compute_cycles == 32'd24) &&
                   ($instruction_count == 32'd28) &&
                   (|cpu/xreg[11]>>5$value == 32'h05FC0302) &&
                   (|cpu/xreg[12]>>5$value == 32'h04030201) &&
                   (|cpu/xreg[5]>>5$value == 32'd2) &&
                   (|cpu/xreg[6]>>5$value == 32'd3) &&
                   (|cpu/xreg[7]>>5$value == 32'hFFFFFFFC) &&
                   (|cpu/xreg[8]>>5$value == 32'd5) &&
                   (|cpu/xreg[13]>>5$value == 32'd1) &&
                   (|cpu/xreg[14]>>5$value == 32'd2) &&
                   (|cpu/xreg[15]>>5$value == 32'd3) &&
                   (|cpu/xreg[16]>>5$value == 32'd4) &&
                   (|cpu/xreg[17]>>5$value == 32'd2) &&
                   (|cpu/xreg[18]>>5$value == 32'd6) &&
                   (|cpu/xreg[19]>>5$value == 32'hFFFFFFF4) &&
                   (|cpu/xreg[20]>>5$value == 32'd20) &&
                   (|cpu/xreg[21]>>5$value == 32'd8) &&
                   (|cpu/xreg[22]>>5$value == 32'd8) &&
                   (|cpu/xreg[23]>>5$value == 32'd16) &&
                   (|cpu/xreg[24]>>5$value == 32'hFFFFFFFF) &&
                   (|cpu/xreg[10]>>5$value == 32'd16);

   *failed = 1'b0;

   |cpu
      m4+imem(@0)
      m4+rf(@0, @0)

   m4+cpu_viz(@4)

\SV
   endmodule
