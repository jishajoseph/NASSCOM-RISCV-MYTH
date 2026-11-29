\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])
\SV
   m4_makerchip_module
\TLV
   // Standard RISC-V Performance Baseline
   // Stage 2: Signed INT8 Extraction and Multiplication
   // Instructions: ADD, ADDI, LUI, SLLI, SRAI, MUL

   // Initialize packed activations
   m4_asm(LUI, r11, 00000101111111000000)
   m4_asm(ADDI, r11, r11, 001100000010)

   // Initialize packed weights
   m4_asm(LUI, r12, 00000100000000110000)
   m4_asm(ADDI, r12, r12, 001000000001)

   // Placeholders for shift instructions
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)
   m4_asm(ADD, r0, r0, r0)

   // NEW: Placeholder for MUL instruction
   m4_asm(ADD, r0, r0, r0)

   // Final NOP
   m4_asm(ADD, r0, r0, r0)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         // Reset
         $reset = *reset;

         // Program Counter
         // NEW: Stop at PC = 36
         $pc[31:0] = >>1$reset ? 32'd0 :
                     (>>1$pc == 32'd36) ? 32'd36 :
                     >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         // Manually encoded standard instructions
         // NEW: MUL at PC = 32
         $instr[31:0] =
            ($pc == 32'd16) ? 32'h01859293 :
            ($pc == 32'd20) ? 32'h4182D293 :
            ($pc == 32'd24) ? 32'h00859313 :
            ($pc == 32'd28) ? 32'h41835313 :
            ($pc == 32'd32) ? 32'h026283B3 :
            $imem_rd_data[31:0];

         // Instruction Fields
         $opcode[6:0] = $instr[6:0];
         $rd[4:0] = $instr[11:7];
         $funct3[2:0] = $instr[14:12];
         $rs1[4:0] = $instr[19:15];
         $rs2[4:0] = $instr[24:20];
         $funct7[6:0] = $instr[31:25];

         // Shift Amount
         $shamt[4:0] = $instr[24:20];

         // Instruction Decoder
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

         // SLLI Decoder
         $is_slli = $is_i_instr &&
                    ($funct3 == 3'b001) &&
                    ($funct7 == 7'b0000000);

         // SRAI Decoder
         $is_srai = $is_i_instr &&
                    ($funct3 == 3'b101) &&
                    ($funct7 == 7'b0100000);

         // NEW: MUL Decoder
         $is_mul = $is_r_instr &&
                   ($funct3 == 3'b000) &&
                   ($funct7 == 7'b0000001);

         // Immediate Generation
         $imm[31:0] =
            {{21{$instr[31]}}, $instr[30:20]};

         // LUI Immediate Generation
         $lui_result[31:0] =
            {$instr[31:12], 12'b0};

         // Register File Read
         // NEW: Include MUL in read enables
         $rf_rd_en1 = !$reset &&
            ($is_add || $is_addi ||
             $is_slli || $is_srai || $is_mul);

         $rf_rd_en2 = !$reset &&
            ($is_add || $is_mul);

         $rf_rd_index1[4:0] = $rs1;
         $rf_rd_index2[4:0] = $rs2;

         $src1_value[31:0] = $rf_rd_data1;
         $src2_value[31:0] = $rf_rd_data2;

         // SLLI Execution
         $slli_result[31:0] =
            $src1_value << $shamt;

         // SRAI Execution
         // Explicit sign extension
         $sign_extended[63:0] =
            {{32{$src1_value[31]}}, $src1_value};

         $shifted[63:0] =
            $sign_extended >> $shamt;

         $srai_result[31:0] =
            $shifted[31:0];

         // NEW: Standard MUL Execution
         $mul_result[31:0] =
            $src1_value * $src2_value;

         // Execution Result Selection
         // NEW: Include MUL result
         $result[31:0] =
            $is_add ? $src1_value + $src2_value :
            $is_addi ? $src1_value + $imm :
            $is_lui ? $lui_result :
            $is_slli ? $slli_result :
            $is_srai ? $srai_result :
            $is_mul ? $mul_result :
            32'd0;

         // Register Writeback
         // NEW: Enable writeback for MUL
         $rf_wr_en = !$reset &&
            ($is_add || $is_addi || $is_lui ||
             $is_slli || $is_srai || $is_mul) &&
            ($rd != 5'd0);

         $rf_wr_index[4:0] = $rd;
         $rf_wr_data[31:0] = $result;

         // Self-checking Testbench
         // NEW: Verify multiplication result in x7
         *passed = !$reset &&
                   ($pc == 32'd36) &&
                   (|cpu/xreg[11]>>5$value == 32'h05FC0302) &&
                   (|cpu/xreg[12]>>5$value == 32'h04030201) &&
                   (|cpu/xreg[5]>>5$value == 32'h00000002) &&
                   (|cpu/xreg[6]>>5$value == 32'hFFFFFFFC) &&
                   (|cpu/xreg[7]>>5$value == 32'hFFFFFFF8);

   *failed = 1'b0;

   |cpu
      m4+imem(@0)
      m4+rf(@0, @0)

   m4+cpu_viz(@4)

\SV
   endmodule
