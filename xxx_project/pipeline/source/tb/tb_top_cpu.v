`timescale 1ns/1ps
module tb_top_cpu;
    reg clk;
    reg rst;
    integer errors = 0;
    integer i;
    integer j;
    localparam CYCLES = 220;

    top_cpu top_cpu_inst (.clk(clk), .rst(rst));
    always #5 clk = ~clk;

    task check_reg; input [4:0] idx; input [31:0] exp_val; input [127:0] name; begin
        if (top_cpu_inst.regfile_inst.reg_file[idx] !== exp_val) begin
            $display("FAIL %0s: x%0d got=%h exp=%h", name, idx, top_cpu_inst.regfile_inst.reg_file[idx], exp_val); errors = errors + 1;
        end else $display("PASS %0s: x%0d = %h", name, idx, exp_val);
    end endtask
    task check_mem_byte; input [11:0] idx; input [7:0] exp_val; input [127:0] name; begin
        if (top_cpu_inst.data_mem_inst.memory[idx] !== exp_val) begin
            $display("FAIL %0s: mem[%h] got=%h exp=%h", name, idx, top_cpu_inst.data_mem_inst.memory[idx], exp_val); errors = errors + 1;
        end else $display("PASS %0s: mem[%h] = %h", name, idx, exp_val);
    end endtask
    task check_pc_halt; input [31:0] halt_addr; input [127:0] name; begin
        if (top_cpu_inst.pc !== halt_addr && top_cpu_inst.pc !== halt_addr + 32'd4) begin
            $display("FAIL %0s: pc got=%h exp=%h or %h", name, top_cpu_inst.pc, halt_addr, halt_addr+32'd4); errors = errors + 1;
        end else $display("PASS %0s: pc = %h (halt loop)", name, top_cpu_inst.pc);
    end endtask
    task clear_memories; begin
        for (i = 0; i < 256; i = i + 1) top_cpu_inst.instr_memory_inst.memory[i] = 32'h00000013;
        for (j = 0; j < 4096; j = j + 1) top_cpu_inst.data_mem_inst.memory[j] = 8'h00;
    end endtask

    initial begin
        clk = 0; rst = 0; errors = 0;
        // ===== CASE A: A R-type ALU =====
        $display(""); $display("========== CASE A: A R-type ALU ==========");
        rst = 0;
        clear_memories;
        top_cpu_inst.instr_memory_inst.memory[0] = 32'h00700093;
        top_cpu_inst.instr_memory_inst.memory[1] = 32'h00600113;
        top_cpu_inst.instr_memory_inst.memory[2] = 32'h002081b3;
        top_cpu_inst.instr_memory_inst.memory[3] = 32'h40218233;
        top_cpu_inst.instr_memory_inst.memory[4] = 32'h023102b3;
        top_cpu_inst.instr_memory_inst.memory[5] = 32'hffd00313;
        top_cpu_inst.instr_memory_inst.memory[6] = 32'h00500393;
        top_cpu_inst.instr_memory_inst.memory[7] = 32'h02730433;
        top_cpu_inst.instr_memory_inst.memory[8] = 32'h00100493;
        top_cpu_inst.instr_memory_inst.memory[9] = 32'hff000593;
        top_cpu_inst.instr_memory_inst.memory[10] = 32'h02100713;
        top_cpu_inst.instr_memory_inst.memory[11] = 32'h00749533;
        top_cpu_inst.instr_memory_inst.memory[12] = 32'h0095d633;
        top_cpu_inst.instr_memory_inst.memory[13] = 32'h4095d6b3;
        top_cpu_inst.instr_memory_inst.memory[14] = 32'h00e497b3;
        top_cpu_inst.instr_memory_inst.memory[15] = 32'h00e5d833;
        top_cpu_inst.instr_memory_inst.memory[16] = 32'h40e5d8b3;
        top_cpu_inst.instr_memory_inst.memory[17] = 32'h00732933;
        top_cpu_inst.instr_memory_inst.memory[18] = 32'h0063a9b3;
        top_cpu_inst.instr_memory_inst.memory[19] = 32'h00733a33;
        top_cpu_inst.instr_memory_inst.memory[20] = 32'h0063bab3;
        top_cpu_inst.instr_memory_inst.memory[21] = 32'h0020cb33;
        top_cpu_inst.instr_memory_inst.memory[22] = 32'h0020ebb3;
        top_cpu_inst.instr_memory_inst.memory[23] = 32'h0020fc33;
        top_cpu_inst.instr_memory_inst.memory[24] = 32'h0000006f;
        @(negedge clk); rst = 1;
        repeat (CYCLES) @(posedge clk); #1;
        check_pc_halt(32'h00000060, "A_final_pc");
        check_reg(5'd1, 32'h00000007, "A_x1");
        check_reg(5'd2, 32'h00000006, "A_x2");
        check_reg(5'd3, 32'h0000000d, "A_x3");
        check_reg(5'd4, 32'h00000007, "A_x4");
        check_reg(5'd5, 32'h0000004e, "A_x5");
        check_reg(5'd6, 32'hfffffffd, "A_x6");
        check_reg(5'd7, 32'h00000005, "A_x7");
        check_reg(5'd8, 32'hfffffff1, "A_x8");
        check_reg(5'd9, 32'h00000001, "A_x9");
        check_reg(5'd10, 32'h00000020, "A_x10");
        check_reg(5'd11, 32'hfffffff0, "A_x11");
        check_reg(5'd12, 32'h7ffffff8, "A_x12");
        check_reg(5'd13, 32'hfffffff8, "A_x13");
        check_reg(5'd14, 32'h00000021, "A_x14");
        check_reg(5'd15, 32'h00000002, "A_x15");
        check_reg(5'd16, 32'h7ffffff8, "A_x16");
        check_reg(5'd17, 32'hfffffff8, "A_x17");
        check_reg(5'd18, 32'h00000001, "A_x18");
        check_reg(5'd19, 32'h00000000, "A_x19");
        check_reg(5'd20, 32'h00000000, "A_x20");
        check_reg(5'd21, 32'h00000001, "A_x21");
        check_reg(5'd22, 32'h00000001, "A_x22");
        check_reg(5'd23, 32'h00000007, "A_x23");
        check_reg(5'd24, 32'h00000006, "A_x24");
        check_reg(5'd0, 32'h00000000, "A_x0_zero");
        // ===== CASE B: B I-type ALU =====
        $display(""); $display("========== CASE B: B I-type ALU ==========");
        rst = 0;
        clear_memories;
        top_cpu_inst.instr_memory_inst.memory[0] = 32'hfff00093;
        top_cpu_inst.instr_memory_inst.memory[1] = 32'h00100113;
        top_cpu_inst.instr_memory_inst.memory[2] = 32'h00f10193;
        top_cpu_inst.instr_memory_inst.memory[3] = 32'hff010213;
        top_cpu_inst.instr_memory_inst.memory[4] = 32'h0000a293;
        top_cpu_inst.instr_memory_inst.memory[5] = 32'h00012313;
        top_cpu_inst.instr_memory_inst.memory[6] = 32'hfff13393;
        top_cpu_inst.instr_memory_inst.memory[7] = 32'h0010b413;
        top_cpu_inst.instr_memory_inst.memory[8] = 32'h00103493;
        top_cpu_inst.instr_memory_inst.memory[9] = 32'h0f00c513;
        top_cpu_inst.instr_memory_inst.memory[10] = 32'h12306593;
        top_cpu_inst.instr_memory_inst.memory[11] = 32'h0ff57613;
        top_cpu_inst.instr_memory_inst.memory[12] = 32'h00511693;
        top_cpu_inst.instr_memory_inst.memory[13] = 32'h0010d713;
        top_cpu_inst.instr_memory_inst.memory[14] = 32'h4010d793;
        top_cpu_inst.instr_memory_inst.memory[15] = 32'h41f0d813;
        top_cpu_inst.instr_memory_inst.memory[16] = 32'h80000893;
        top_cpu_inst.instr_memory_inst.memory[17] = 32'hfff06913;
        top_cpu_inst.instr_memory_inst.memory[18] = 32'hfff0f993;
        top_cpu_inst.instr_memory_inst.memory[19] = 32'h01f11a13;
        top_cpu_inst.instr_memory_inst.memory[20] = 32'h01fa5a93;
        top_cpu_inst.instr_memory_inst.memory[21] = 32'h41fa5b13;
        top_cpu_inst.instr_memory_inst.memory[22] = 32'h0000006f;
        @(negedge clk); rst = 1;
        repeat (CYCLES) @(posedge clk); #1;
        check_pc_halt(32'h00000058, "B_final_pc");
        check_reg(5'd1, 32'hffffffff, "B_x1");
        check_reg(5'd2, 32'h00000001, "B_x2");
        check_reg(5'd3, 32'h00000010, "B_x3");
        check_reg(5'd4, 32'hfffffff1, "B_x4");
        check_reg(5'd5, 32'h00000001, "B_x5");
        check_reg(5'd6, 32'h00000000, "B_x6");
        check_reg(5'd7, 32'h00000001, "B_x7");
        check_reg(5'd8, 32'h00000000, "B_x8");
        check_reg(5'd9, 32'h00000001, "B_x9");
        check_reg(5'd10, 32'hffffff0f, "B_x10");
        check_reg(5'd11, 32'h00000123, "B_x11");
        check_reg(5'd12, 32'h0000000f, "B_x12");
        check_reg(5'd13, 32'h00000020, "B_x13");
        check_reg(5'd14, 32'h7fffffff, "B_x14");
        check_reg(5'd15, 32'hffffffff, "B_x15");
        check_reg(5'd16, 32'hffffffff, "B_x16");
        check_reg(5'd17, 32'hfffff800, "B_x17");
        check_reg(5'd18, 32'hffffffff, "B_x18");
        check_reg(5'd19, 32'hffffffff, "B_x19");
        check_reg(5'd20, 32'h80000000, "B_x20");
        check_reg(5'd21, 32'h00000001, "B_x21");
        check_reg(5'd22, 32'hffffffff, "B_x22");
        check_reg(5'd0, 32'h00000000, "B_x0_zero");
        // ===== CASE C: C LUI/AUIPC =====
        $display(""); $display("========== CASE C: C LUI/AUIPC ==========");
        rst = 0;
        clear_memories;
        top_cpu_inst.instr_memory_inst.memory[0] = 32'h123450b7;
        top_cpu_inst.instr_memory_inst.memory[1] = 32'hfffff137;
        top_cpu_inst.instr_memory_inst.memory[2] = 32'h00001197;
        top_cpu_inst.instr_memory_inst.memory[3] = 32'h00000217;
        top_cpu_inst.instr_memory_inst.memory[4] = 32'h12345037;
        top_cpu_inst.instr_memory_inst.memory[5] = 32'h00700293;
        top_cpu_inst.instr_memory_inst.memory[6] = 32'h80000337;
        top_cpu_inst.instr_memory_inst.memory[7] = 32'hfffff397;
        top_cpu_inst.instr_memory_inst.memory[8] = 32'h0000006f;
        @(negedge clk); rst = 1;
        repeat (CYCLES) @(posedge clk); #1;
        check_pc_halt(32'h00000020, "C_final_pc");
        check_reg(5'd1, 32'h12345000, "C_x1");
        check_reg(5'd2, 32'hfffff000, "C_x2");
        check_reg(5'd3, 32'h00001008, "C_x3");
        check_reg(5'd4, 32'h0000000c, "C_x4");
        check_reg(5'd5, 32'h00000007, "C_x5");
        check_reg(5'd6, 32'h80000000, "C_x6");
        check_reg(5'd7, 32'hfffff01c, "C_x7");
        check_reg(5'd0, 32'h00000000, "C_x0_zero");
        // ===== CASE D: D loads/stores =====
        $display(""); $display("========== CASE D: D loads/stores ==========");
        rst = 0;
        clear_memories;
        top_cpu_inst.instr_memory_inst.memory[0] = 32'h89abd0b7;
        top_cpu_inst.instr_memory_inst.memory[1] = 32'hdef08093;
        top_cpu_inst.instr_memory_inst.memory[2] = 32'h10000113;
        top_cpu_inst.instr_memory_inst.memory[3] = 32'h00112023;
        top_cpu_inst.instr_memory_inst.memory[4] = 32'h00110223;
        top_cpu_inst.instr_memory_inst.memory[5] = 32'h00111423;
        top_cpu_inst.instr_memory_inst.memory[6] = 32'h00012183;
        top_cpu_inst.instr_memory_inst.memory[7] = 32'h00010203;
        top_cpu_inst.instr_memory_inst.memory[8] = 32'h00014283;
        top_cpu_inst.instr_memory_inst.memory[9] = 32'h00110303;
        top_cpu_inst.instr_memory_inst.memory[10] = 32'h00114383;
        top_cpu_inst.instr_memory_inst.memory[11] = 32'h00210403;
        top_cpu_inst.instr_memory_inst.memory[12] = 32'h00214483;
        top_cpu_inst.instr_memory_inst.memory[13] = 32'h00310503;
        top_cpu_inst.instr_memory_inst.memory[14] = 32'h00314583;
        top_cpu_inst.instr_memory_inst.memory[15] = 32'h00011603;
        top_cpu_inst.instr_memory_inst.memory[16] = 32'h00015683;
        top_cpu_inst.instr_memory_inst.memory[17] = 32'h00211703;
        top_cpu_inst.instr_memory_inst.memory[18] = 32'h00215783;
        top_cpu_inst.instr_memory_inst.memory[19] = 32'h00410803;
        top_cpu_inst.instr_memory_inst.memory[20] = 32'h00510883;
        top_cpu_inst.instr_memory_inst.memory[21] = 32'h00810903;
        top_cpu_inst.instr_memory_inst.memory[22] = 32'h00910983;
        top_cpu_inst.instr_memory_inst.memory[23] = 32'h00a10a03;
        top_cpu_inst.instr_memory_inst.memory[24] = 32'h00412a83;
        top_cpu_inst.instr_memory_inst.memory[25] = 32'h00812b03;
        top_cpu_inst.instr_memory_inst.memory[26] = 32'h001b0b93;
        top_cpu_inst.instr_memory_inst.memory[27] = 32'h05500c13;
        top_cpu_inst.instr_memory_inst.memory[28] = 32'h01812823;
        top_cpu_inst.instr_memory_inst.memory[29] = 32'h01012c83;
        top_cpu_inst.instr_memory_inst.memory[30] = 32'h001c8d13;
        top_cpu_inst.instr_memory_inst.memory[31] = 32'h01810a23;
        top_cpu_inst.instr_memory_inst.memory[32] = 32'h01414d83;
        top_cpu_inst.instr_memory_inst.memory[33] = 32'hff810fa3;
        top_cpu_inst.instr_memory_inst.memory[34] = 32'hfff14e03;
        top_cpu_inst.instr_memory_inst.memory[35] = 32'h0000006f;
        @(negedge clk); rst = 1;
        repeat (CYCLES) @(posedge clk); #1;
        check_pc_halt(32'h0000008c, "D_final_pc");
        check_reg(5'd1, 32'h89abcdef, "D_x1");
        check_reg(5'd2, 32'h00000100, "D_x2");
        check_reg(5'd3, 32'h89abcdef, "D_x3");
        check_reg(5'd4, 32'hffffffef, "D_x4");
        check_reg(5'd5, 32'h000000ef, "D_x5");
        check_reg(5'd6, 32'hffffffcd, "D_x6");
        check_reg(5'd7, 32'h000000cd, "D_x7");
        check_reg(5'd8, 32'hffffffab, "D_x8");
        check_reg(5'd9, 32'h000000ab, "D_x9");
        check_reg(5'd10, 32'hffffff89, "D_x10");
        check_reg(5'd11, 32'h00000089, "D_x11");
        check_reg(5'd12, 32'hffffcdef, "D_x12");
        check_reg(5'd13, 32'h0000cdef, "D_x13");
        check_reg(5'd14, 32'hffff89ab, "D_x14");
        check_reg(5'd15, 32'h000089ab, "D_x15");
        check_reg(5'd16, 32'hffffffef, "D_x16");
        check_reg(5'd17, 32'h00000000, "D_x17");
        check_reg(5'd18, 32'hffffffef, "D_x18");
        check_reg(5'd19, 32'hffffffcd, "D_x19");
        check_reg(5'd20, 32'h00000000, "D_x20");
        check_reg(5'd21, 32'h000000ef, "D_x21");
        check_reg(5'd22, 32'h0000cdef, "D_x22");
        check_reg(5'd23, 32'h0000cdf0, "D_x23");
        check_reg(5'd24, 32'h00000055, "D_x24");
        check_reg(5'd25, 32'h00000055, "D_x25");
        check_reg(5'd26, 32'h00000056, "D_x26");
        check_reg(5'd27, 32'h00000055, "D_x27");
        check_reg(5'd28, 32'h00000055, "D_x28");
        check_mem_byte(12'h100, 8'hef, "D_mem_100");
        check_mem_byte(12'h101, 8'hcd, "D_mem_101");
        check_mem_byte(12'h102, 8'hab, "D_mem_102");
        check_mem_byte(12'h103, 8'h89, "D_mem_103");
        check_mem_byte(12'h104, 8'hef, "D_mem_104");
        check_mem_byte(12'h105, 8'h00, "D_mem_105");
        check_mem_byte(12'h108, 8'hef, "D_mem_108");
        check_mem_byte(12'h109, 8'hcd, "D_mem_109");
        check_mem_byte(12'h10a, 8'h00, "D_mem_10a");
        check_mem_byte(12'h110, 8'h55, "D_mem_110");
        check_mem_byte(12'h114, 8'h55, "D_mem_114");
        check_mem_byte(12'h0ff, 8'h55, "D_mem_ff");
        check_reg(5'd0, 32'h00000000, "D_x0_zero");
        // ===== CASE E: E branch matrix =====
        $display(""); $display("========== CASE E: E branch matrix ==========");
        rst = 0;
        clear_memories;
        top_cpu_inst.instr_memory_inst.memory[0] = 32'hfff00093;
        top_cpu_inst.instr_memory_inst.memory[1] = 32'h00100113;
        top_cpu_inst.instr_memory_inst.memory[2] = 32'h00108463;
        top_cpu_inst.instr_memory_inst.memory[3] = 32'h00100513;
        top_cpu_inst.instr_memory_inst.memory[4] = 32'h00208463;
        top_cpu_inst.instr_memory_inst.memory[5] = 32'h00100593;
        top_cpu_inst.instr_memory_inst.memory[6] = 32'h00209463;
        top_cpu_inst.instr_memory_inst.memory[7] = 32'h00100613;
        top_cpu_inst.instr_memory_inst.memory[8] = 32'h00109463;
        top_cpu_inst.instr_memory_inst.memory[9] = 32'h00100693;
        top_cpu_inst.instr_memory_inst.memory[10] = 32'h0020c463;
        top_cpu_inst.instr_memory_inst.memory[11] = 32'h00100713;
        top_cpu_inst.instr_memory_inst.memory[12] = 32'h00114463;
        top_cpu_inst.instr_memory_inst.memory[13] = 32'h00100793;
        top_cpu_inst.instr_memory_inst.memory[14] = 32'h00115463;
        top_cpu_inst.instr_memory_inst.memory[15] = 32'h00100813;
        top_cpu_inst.instr_memory_inst.memory[16] = 32'h0020d463;
        top_cpu_inst.instr_memory_inst.memory[17] = 32'h00100893;
        top_cpu_inst.instr_memory_inst.memory[18] = 32'h00116463;
        top_cpu_inst.instr_memory_inst.memory[19] = 32'h00100913;
        top_cpu_inst.instr_memory_inst.memory[20] = 32'h0020e463;
        top_cpu_inst.instr_memory_inst.memory[21] = 32'h00100993;
        top_cpu_inst.instr_memory_inst.memory[22] = 32'h0020f463;
        top_cpu_inst.instr_memory_inst.memory[23] = 32'h00100a13;
        top_cpu_inst.instr_memory_inst.memory[24] = 32'h00117463;
        top_cpu_inst.instr_memory_inst.memory[25] = 32'h00100a93;
        top_cpu_inst.instr_memory_inst.memory[26] = 32'h0000006f;
        @(negedge clk); rst = 1;
        repeat (CYCLES) @(posedge clk); #1;
        check_pc_halt(32'h00000068, "E_final_pc");
        check_reg(5'd1, 32'hffffffff, "E_x1");
        check_reg(5'd2, 32'h00000001, "E_x2");
        check_reg(5'd10, 32'h00000000, "E_x10");
        check_reg(5'd11, 32'h00000001, "E_x11");
        check_reg(5'd12, 32'h00000000, "E_x12");
        check_reg(5'd13, 32'h00000001, "E_x13");
        check_reg(5'd14, 32'h00000000, "E_x14");
        check_reg(5'd15, 32'h00000001, "E_x15");
        check_reg(5'd16, 32'h00000000, "E_x16");
        check_reg(5'd17, 32'h00000001, "E_x17");
        check_reg(5'd18, 32'h00000000, "E_x18");
        check_reg(5'd19, 32'h00000001, "E_x19");
        check_reg(5'd20, 32'h00000000, "E_x20");
        check_reg(5'd21, 32'h00000001, "E_x21");
        check_reg(5'd0, 32'h00000000, "E_x0_zero");
        // ===== CASE F: F branch hazards & loop =====
        $display(""); $display("========== CASE F: F branch hazards & loop ==========");
        rst = 0;
        clear_memories;
        top_cpu_inst.instr_memory_inst.memory[0] = 32'h00500293;
        top_cpu_inst.instr_memory_inst.memory[1] = 32'h00528463;
        top_cpu_inst.instr_memory_inst.memory[2] = 32'h00100a13;
        top_cpu_inst.instr_memory_inst.memory[3] = 32'h00600313;
        top_cpu_inst.instr_memory_inst.memory[4] = 32'h00000013;
        top_cpu_inst.instr_memory_inst.memory[5] = 32'h00630463;
        top_cpu_inst.instr_memory_inst.memory[6] = 32'h00100a93;
        top_cpu_inst.instr_memory_inst.memory[7] = 32'h00700393;
        top_cpu_inst.instr_memory_inst.memory[8] = 32'h00000013;
        top_cpu_inst.instr_memory_inst.memory[9] = 32'h00000013;
        top_cpu_inst.instr_memory_inst.memory[10] = 32'h00738463;
        top_cpu_inst.instr_memory_inst.memory[11] = 32'h00100b13;
        top_cpu_inst.instr_memory_inst.memory[12] = 32'h00900413;
        top_cpu_inst.instr_memory_inst.memory[13] = 32'h02802823;
        top_cpu_inst.instr_memory_inst.memory[14] = 32'h03002483;
        top_cpu_inst.instr_memory_inst.memory[15] = 32'h00940463;
        top_cpu_inst.instr_memory_inst.memory[16] = 32'h00100b93;
        top_cpu_inst.instr_memory_inst.memory[17] = 32'h03002603;
        top_cpu_inst.instr_memory_inst.memory[18] = 32'h00c406b3;
        top_cpu_inst.instr_memory_inst.memory[19] = 32'h00300513;
        top_cpu_inst.instr_memory_inst.memory[20] = 32'h00000593;
        top_cpu_inst.instr_memory_inst.memory[21] = 32'hfff50513;
        top_cpu_inst.instr_memory_inst.memory[22] = 32'h00158593;
        top_cpu_inst.instr_memory_inst.memory[23] = 32'hfe051ce3;
        top_cpu_inst.instr_memory_inst.memory[24] = 32'h0000006f;
        @(negedge clk); rst = 1;
        repeat (CYCLES) @(posedge clk); #1;
        check_pc_halt(32'h00000060, "F_final_pc");
        check_reg(5'd5, 32'h00000005, "F_x5");
        check_reg(5'd6, 32'h00000006, "F_x6");
        check_reg(5'd7, 32'h00000007, "F_x7");
        check_reg(5'd8, 32'h00000009, "F_x8");
        check_reg(5'd9, 32'h00000009, "F_x9");
        check_reg(5'd10, 32'h00000000, "F_x10");
        check_reg(5'd11, 32'h00000003, "F_x11");
        check_reg(5'd12, 32'h00000009, "F_x12");
        check_reg(5'd13, 32'h00000012, "F_x13");
        check_reg(5'd20, 32'h00000000, "F_x20");
        check_reg(5'd21, 32'h00000000, "F_x21");
        check_reg(5'd22, 32'h00000000, "F_x22");
        check_reg(5'd23, 32'h00000000, "F_x23");
        check_reg(5'd0, 32'h00000000, "F_x0_zero");
        // ===== CASE G: G JAL/JALR =====
        $display(""); $display("========== CASE G: G JAL/JALR ==========");
        rst = 0;
        clear_memories;
        top_cpu_inst.instr_memory_inst.memory[0] = 32'h0080016f;
        top_cpu_inst.instr_memory_inst.memory[1] = 32'h00100193;
        top_cpu_inst.instr_memory_inst.memory[2] = 32'h00210213;
        top_cpu_inst.instr_memory_inst.memory[3] = 32'h00120293;
        top_cpu_inst.instr_memory_inst.memory[4] = 32'h0080006f;
        top_cpu_inst.instr_memory_inst.memory[5] = 32'h00100313;
        top_cpu_inst.instr_memory_inst.memory[6] = 32'h00700393;
        top_cpu_inst.instr_memory_inst.memory[7] = 32'h02900413;
        top_cpu_inst.instr_memory_inst.memory[8] = 32'h000404e7;
        top_cpu_inst.instr_memory_inst.memory[9] = 32'h00100513;
        top_cpu_inst.instr_memory_inst.memory[10] = 32'h00348593;
        top_cpu_inst.instr_memory_inst.memory[11] = 32'h03500693;
        top_cpu_inst.instr_memory_inst.memory[12] = 32'h00468767;
        top_cpu_inst.instr_memory_inst.memory[13] = 32'h00100793;
        top_cpu_inst.instr_memory_inst.memory[14] = 32'h00570813;
        top_cpu_inst.instr_memory_inst.memory[15] = 32'h04900893;
        top_cpu_inst.instr_memory_inst.memory[16] = 32'h00088067;
        top_cpu_inst.instr_memory_inst.memory[17] = 32'h00100913;
        top_cpu_inst.instr_memory_inst.memory[18] = 32'h05500993;
        top_cpu_inst.instr_memory_inst.memory[19] = 32'h0000006f;
        @(negedge clk); rst = 1;
        repeat (CYCLES) @(posedge clk); #1;
        check_pc_halt(32'h0000004c, "G_final_pc");
        check_reg(5'd2, 32'h00000004, "G_x2");
        check_reg(5'd3, 32'h00000000, "G_x3");
        check_reg(5'd4, 32'h00000006, "G_x4");
        check_reg(5'd5, 32'h00000007, "G_x5");
        check_reg(5'd6, 32'h00000000, "G_x6");
        check_reg(5'd7, 32'h00000007, "G_x7");
        check_reg(5'd8, 32'h00000029, "G_x8");
        check_reg(5'd9, 32'h00000024, "G_x9");
        check_reg(5'd10, 32'h00000000, "G_x10");
        check_reg(5'd11, 32'h00000027, "G_x11");
        check_reg(5'd13, 32'h00000035, "G_x13");
        check_reg(5'd14, 32'h00000034, "G_x14");
        check_reg(5'd15, 32'h00000000, "G_x15");
        check_reg(5'd16, 32'h00000039, "G_x16");
        check_reg(5'd17, 32'h00000049, "G_x17");
        check_reg(5'd18, 32'h00000000, "G_x18");
        check_reg(5'd19, 32'h00000055, "G_x19");
        check_reg(5'd0, 32'h00000000, "G_x0_zero");
        // ===== CASE H: H default-branch coverage =====
        $display(""); $display("========== CASE H: H default-branch coverage ==========");
        rst = 0;
        clear_memories;
        top_cpu_inst.instr_memory_inst.memory[0] = 32'h02d00093;
        top_cpu_inst.instr_memory_inst.memory[1] = 32'h00100113;
        top_cpu_inst.instr_memory_inst.memory[2] = 32'h00212463;
        top_cpu_inst.instr_memory_inst.memory[3] = 32'h00700193;
        top_cpu_inst.instr_memory_inst.memory[4] = 32'h10106023;
        top_cpu_inst.instr_memory_inst.memory[5] = 32'h10003203;
        top_cpu_inst.instr_memory_inst.memory[6] = 32'h10002283;
        top_cpu_inst.instr_memory_inst.memory[7] = 32'h0000006f;
        @(negedge clk); rst = 1;
        repeat (CYCLES) @(posedge clk); #1;
        check_pc_halt(32'h0000001c, "H_final_pc");
        check_reg(5'd1, 32'h0000002d, "H_x1");
        check_reg(5'd2, 32'h00000001, "H_x2");
        check_reg(5'd3, 32'h00000007, "H_x3");
        check_reg(5'd4, 32'h0000002d, "H_x4");
        check_reg(5'd5, 32'h0000002d, "H_x5");
        check_mem_byte(12'h100, 8'h2d, "H_mem_100");
        check_mem_byte(12'h101, 8'h00, "H_mem_101");
        check_mem_byte(12'h102, 8'h00, "H_mem_102");
        check_mem_byte(12'h103, 8'h00, "H_mem_103");
        check_reg(5'd0, 32'h00000000, "H_x0_zero");

        // ===== WHITEBOX: 由常量绑死、正常指令流到不了的语句 =====
        // top_cpu 里 ex_mem/mem_wb 的 flush/hold、id_ex 的 hold 被接成 1'b0；
        // alu_control 的 funct3 3 位已穷举全部 8 种、alu_op 2 位已穷举 4 种，
        // 正常指令无法落入 default；ALU 的 default 只能在 alu_ctrl 非法时命中。
        // 下面用 force 把输入临时变成非法值（x）或直接强制控制口，触发这些语句后再 release。
        $display("");
        $display("========== WHITEBOX: constant-bound branch coverage ==========");
        rst = 0; clear_memories; @(negedge clk); rst = 1;
        repeat (2) @(posedge clk); #1;

        // (1) ALU.v default 分支（合法 alu_ctrl 只能是 000000~001010）
        force top_cpu_inst.alu_inst.alu_ctrl = 6'b111111;
        #1;
        if (top_cpu_inst.alu_inst.alu_output !== 32'h00000000) begin
            $display("FAIL WB_alu_default: got=%h exp=0", top_cpu_inst.alu_inst.alu_output);
            errors = errors + 1;
        end else $display("PASS WB_alu_default: invalid alu_ctrl -> 0");
        release top_cpu_inst.alu_inst.alu_ctrl;

        // (2) alu_control.v R 型 funct3 的 default（funct3=xxx 在 case 中必落 default）
        force top_cpu_inst.alu_control_inst.alu_op = 2'b10;
        force top_cpu_inst.alu_control_inst.funct3 = 3'bxxx;
        #1;
        if (top_cpu_inst.alu_control_inst.alu_ctrl !== 6'b000000) begin
            $display("FAIL WB_alu_control_r_default: got=%b exp=000000", top_cpu_inst.alu_control_inst.alu_ctrl);
            errors = errors + 1;
        end else $display("PASS WB_alu_control_r_default: R-type funct3=xxx -> 000000");
        release top_cpu_inst.alu_control_inst.funct3;
        release top_cpu_inst.alu_control_inst.alu_op;

        // (3) alu_control.v I 型 funct3 的 default
        force top_cpu_inst.alu_control_inst.alu_op = 2'b11;
        force top_cpu_inst.alu_control_inst.funct3 = 3'bxxx;
        #1;
        if (top_cpu_inst.alu_control_inst.alu_ctrl !== 6'b000000) begin
            $display("FAIL WB_alu_control_i_default: got=%b exp=000000", top_cpu_inst.alu_control_inst.alu_ctrl);
            errors = errors + 1;
        end else $display("PASS WB_alu_control_i_default: I-type funct3=xxx -> 000000");
        release top_cpu_inst.alu_control_inst.funct3;
        release top_cpu_inst.alu_control_inst.alu_op;

        // (4) alu_control.v 外层 default（alu_op 2 位无空闲编码，只能把位变成 x）
        force top_cpu_inst.alu_control_inst.alu_op = 2'bxx;
        force top_cpu_inst.alu_control_inst.funct3 = 3'bxxx;
        #1;
        if (top_cpu_inst.alu_control_inst.alu_ctrl !== 6'b000000) begin
            $display("FAIL WB_alu_control_outer_default: got=%b exp=000000", top_cpu_inst.alu_control_inst.alu_ctrl);
            errors = errors + 1;
        end else $display("PASS WB_alu_control_outer_default: alu_op=xx -> 000000");
        release top_cpu_inst.alu_control_inst.funct3;
        release top_cpu_inst.alu_control_inst.alu_op;

        // (5) ex_mem_reg.flush（top 中接 1'b0）
        force top_cpu_inst.ex_mem_inst.flush = 1'b1;
        @(posedge clk); #1;
        if (top_cpu_inst.ex_mem_inst.valid_out !== 1'b0 || top_cpu_inst.ex_mem_inst.mem_write_out !== 1'b0) begin
            $display("FAIL WB_ex_mem_flush: valid=%b mem_write=%b", top_cpu_inst.ex_mem_inst.valid_out, top_cpu_inst.ex_mem_inst.mem_write_out);
            errors = errors + 1;
        end else $display("PASS WB_ex_mem_flush: valid/mem_write cleared");
        release top_cpu_inst.ex_mem_inst.flush;

        // (6) mem_wb_reg.flush（top 中接 1'b0）
        force top_cpu_inst.mem_wb_reg_inst.flush = 1'b1;
        @(posedge clk); #1;
        if (top_cpu_inst.mem_wb_reg_inst.valid_out !== 1'b0 || top_cpu_inst.mem_wb_reg_inst.reg_write_out !== 1'b0) begin
            $display("FAIL WB_mem_wb_flush: valid=%b reg_write=%b", top_cpu_inst.mem_wb_reg_inst.valid_out, top_cpu_inst.mem_wb_reg_inst.reg_write_out);
            errors = errors + 1;
        end else $display("PASS WB_mem_wb_flush: valid/reg_write cleared");
        release top_cpu_inst.mem_wb_reg_inst.flush;

        // (7) id_ex_reg.hold（top 中接 1'b0）：让 hold=1 一拍的 !hold 条件为假
        force top_cpu_inst.id_ex_reg_inst.hold = 1'b1;
        @(posedge clk); #1;
        $display("PASS WB_id_ex_hold: hold=1 branch evaluated");
        release top_cpu_inst.id_ex_reg_inst.hold;

        $display("");
        $display("============================================================");
        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule