\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])
\SV
   m4_makerchip_module
\TLV
   // Baseline RISC-V processor
   // Standard instruction verification

   m4_asm(ADDI, r11, r0, 1010)
   m4_asm(ADDI, r12, r0, 0101)
   m4_asm(ADD, r10, r11, r12)
   m4_asm(ADD, r0, r0, r0)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         // Reset
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'd0 :
                     (>>1$pc == 32'd12) ? 32'd12 :
                     >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

         // Instruction Fetch
         $imem_rd_en = !$reset;
         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data[31:0];

         // Instruction Fields
         $opcode[6:0] = $instr[6:0];
         $rd[4:0] = $instr[11:7];
         $funct3[2:0] = $instr[14:12];
         $rs1[4:0] = $instr[19:15];
         $rs2[4:0] = $instr[24:20];
         $funct7[6:0] = $instr[31:25];

         // Instruction Decoder
         $is_r_instr = ($opcode == 7'b0110011);
         $is_i_instr = ($opcode == 7'b0010011);

         $is_add = $is_r_instr &&
                   ($funct3 == 3'b000) &&
                   ($funct7 == 7'b0000000);

         $is_addi = $is_i_instr &&
                    ($funct3 == 3'b000);

         // Immediate Generation
         $imm[31:0] =
            {{21{$instr[31]}}, $instr[30:20]};

         // Register File Read
         $rf_rd_en1 = !$reset &&
                      ($is_add || $is_addi);

         $rf_rd_en2 = !$reset && $is_add;

         $rf_rd_index1[4:0] = $rs1;
         $rf_rd_index2[4:0] = $rs2;

         $src1_value[31:0] = $rf_rd_data1;
         $src2_value[31:0] = $rf_rd_data2;

         // Arithmetic Logic Unit
         $result[31:0] =
            $is_add ? $src1_value + $src2_value :
            $is_addi ? $src1_value + $imm :
            32'd0;

         // Register Writeback
         $rf_wr_en = !$reset &&
                     ($is_add || $is_addi) &&
                     ($rd != 5'd0);

         $rf_wr_index[4:0] = $rd;
         $rf_wr_data[31:0] = $result;

         // Self-checking Testbench
         *passed = !$reset &&
                   ($pc == 32'd12) &&
                   (|cpu/xreg[10]>>5$value == 32'd15);

   *failed = 1'b0;

   |cpu
      m4+imem(@0)
      m4+rf(@0, @0)

   m4+cpu_viz(@4)

\SV
   endmodule
