`timescale 1ns / 1ps
import my_package::*;
`include "defines.vh"

module mem_data_tb;
    logic clk = 1'b0;
    logic rst = 1'b0;
    logic [31:0] addr_i = '0;
    logic [31:0] wdata = '0;
    logic mem_read_i = 1'b0;
    logic mem_write_i = 1'b0;
    logic sl_done = 1'b1;
    mem_lenth mem_lenth_i = `LS_BYTE;
    logic load_signed = 1'b0;
    logic [31:0] data_o;
    logic stall_o;
    data_trap_t traps_o;

    logic [31:0] inst = '0;
    logic [3:0] aluop;
    logic [31:0] imm;
    logic [4:0] rs1_addr, rs2_addr, rd_addr;
    decode_signal_t decode_sig;
    logic [31:0] rs1_value = '0;
    logic [31:0] rs2_value = '0;
    logic [31:0] alu_result;
    signal_t alu_flags;

    int checks = 0;

    mem_data #(.DEPTH(4)) u_mem_data (
        .addr_i(addr_i),
        .wdata(wdata),
        .mem_read_i(mem_read_i),
        .mem_write_i(mem_write_i),
        .sl_done(sl_done),
        .mem_lenth_i(mem_lenth_i),
        .load_signed(load_signed),
        .clk(clk),
        .rst(rst),
        .data_o(data_o),
        .stall_o(stall_o),
        .traps_o(traps_o)
    );

    decoder u_decoder (
        .inst_I(inst),
        .rst(rst),
        .aluop_O(aluop),
        .imm_O(imm),
        .rs1_O(rs1_addr),
        .rs2_O(rs2_addr),
        .rd_O(rd_addr),
        .decode_sig_t_O(decode_sig)
    );

    alu u_alu (
        .aluop_I(aluop),
        .sign_flag_I(decode_sig.sign_flag),
        .cpm_flag_I(decode_sig.cmp_flag),
        .alurs_imm_I(decode_sig.alusc_imm),
        .rs1_I(rs1_value),
        .rs2_I(rs2_value),
        .imm_I(imm),
        .alu_O(alu_result),
        .alu_sig_t_O(alu_flags)
    );

    task automatic check(input logic condition, input string name);
        checks++;
        if (condition !== 1'b1) begin
            $fatal(1, "FAIL: %s (addr=%h data=%h)", name, addr_i, data_o);
        end else begin
            $display("PASS: %s", name);
        end
    endtask

    task automatic tick;
        #1 clk = 1'b0;
        #1 clk = 1'b1;
        #1;
    endtask

    task automatic prepare_load(input logic [31:0] instruction);
        inst = instruction;
        rs1_value = '0;
        rs2_value = '0;
        #1;
        addr_i = alu_result;
        mem_lenth_i = decode_sig.mem_l;
        load_signed = decode_sig.load_signed;
        mem_read_i = decode_sig.mem_read;
        mem_write_i = 1'b0;
        #1;
        tick();
    endtask

    initial begin
        // Initialize the memory state machine.
        rst = 1'b1;
        tick();
        rst = 1'b0;

        // Store four distinct bytes and verify all byte lanes.
        mem_lenth_i = `LS_BYTE;
        mem_write_i = 1'b1;
        addr_i = 0; wdata = 32'h80; tick();
        addr_i = 1; wdata = 32'h7f; tick();
        addr_i = 2; wdata = 32'h55; tick();
        addr_i = 3; wdata = 32'haa; tick();
        mem_write_i = 1'b0;
        check(u_mem_data.mem[0] === 32'haa55_7f80, "SB selects all four byte lanes");

        // Load byte lanes through decoder, ALU address generation, and RAM.
        prepare_load(32'h0000_8103); // LB 0(x1)
        check(data_o === 32'hffff_ff80, "LB lane 0 sign extension");
        prepare_load(32'h0010_8103); // LB 1(x1)
        check(data_o === 32'h0000_007f, "LB lane 1");
        prepare_load(32'h0030_8103); // LB 3(x1)
        check(data_o === 32'hffff_ffaa, "LB lane 3 sign extension");
        prepare_load(32'h0030_c103); // LBU 3(x1)
        check(data_o === 32'h0000_00aa, "LBU lane 3 zero extension");

        // Store and load both halfword lanes and extension modes.
        mem_write_i = 1'b1;
        mem_read_i = 1'b0;
        mem_lenth_i = `LS_WORD;
        addr_i = 0; wdata = 32'h8001; tick();
        mem_write_i = 1'b0;
        prepare_load(32'h0000_9103); // LH 0(x1)
        check(data_o === 32'hffff_8001, "LH sign extension");
        prepare_load(32'h0000_d103); // LHU 0(x1)
        check(data_o === 32'h0000_8001, "LHU zero extension");

        mem_write_i = 1'b1;
        mem_read_i = 1'b0;
        mem_lenth_i = `LS_WORD;
        addr_i = 2; wdata = 32'h1234; tick();
        mem_write_i = 1'b0;
        prepare_load(32'h0020_9103); // LH 2(x1)
        check(data_o === 32'h0000_1234, "SH selects upper halfword lane");

        // Verify full-word accesses.
        mem_read_i = 1'b0;
        mem_write_i = 1'b1;
        mem_lenth_i = `LS_DUALWORDS;
        addr_i = 0; wdata = 32'h89ab_cdef; tick();
        mem_write_i = 1'b0;
        prepare_load(32'h0000_a103); // LW 0(x1)
        check(data_o === 32'h89ab_cdef, "SW/LW full word");

        // Decoder controls and illegal encodings must not cause side effects.
        inst = 32'h0000_9103; #1;
        check(decode_sig.mem_read && decode_sig.load_signed && decode_sig.mem_l == `LS_WORD,
              "LH decoder controls");
        inst = 32'h0000_d103; #1;
        check(decode_sig.mem_read && !decode_sig.load_signed && decode_sig.mem_l == `LS_WORD,
              "LHU decoder controls");
        inst = 32'h0000_b103; #1;
        check(!decode_sig.mem_read && !decode_sig.reg_write && aluop == `ALU_OP_ERROR,
              "illegal load has no side effects");
        inst = 32'h0000_b023; #1;
        check(!decode_sig.mem_write && !decode_sig.reg_write && aluop == `ALU_OP_ERROR,
              "illegal store has no side effects");

        // Byte accesses are unaligned-safe; halfwords and words enforce alignment.
        mem_read_i = 1'b1;
        mem_lenth_i = `LS_BYTE;
        addr_i = 1;
        #1;
        check(!traps_o.unaligned_trap, "byte access allows any lane");
        mem_lenth_i = `LS_WORD;
        addr_i = 2;
        #1;
        check(!traps_o.unaligned_trap, "halfword access allows aligned lane");
        addr_i = 1;
        #1;
        check(traps_o.unaligned_trap, "misaligned halfword is trapped");
        mem_lenth_i = `LS_DUALWORDS;
        addr_i = 2;
        #1;
        check(traps_o.unaligned_trap, "misaligned word is trapped");

        // DEPTH=4 means byte addresses [0, 15] are valid.
        mem_read_i = 1'b0;
        mem_write_i = 1'b1;
        mem_lenth_i = `LS_DUALWORDS;
        addr_i = 12;
        #1;
        check(!traps_o.accessing_trap, "last valid word address");
        addr_i = 16;
        #1;
        check(traps_o.accessing_trap, "first out-of-range address");
        wdata = 32'hfeed_face;
        tick();
        check(u_mem_data.mem[0] === 32'h89ab_cdef, "out-of-range store is blocked");

        $display("PASS: %0d memory and decoder checks", checks);
        $finish;
    end
endmodule
