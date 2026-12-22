`timescale 1ns / 1ps

module tb_forwarding;
    logic clk = 0;
    logic rst = 1;
    always #10 clk = ~clk;
    riscv_top dut (.clk(clk), .rst(rst));

    task automatic check_reg(input int rd, input logic [31:0] expected);
        if (dut.u_regfiles.registers[rd] !== expected)
            $fatal(1, "x%0d expected %08x, got %08x", rd, expected, dut.u_regfiles.registers[rd]);
    endtask

    initial begin
        #1; // Wait for the ROM's initial $readmemh before installing the test image.
        dut.mem_inst.mem[0]  = 32'h00500093; // addi x1,x0,5
        dut.mem_inst.mem[1]  = 32'h00208093; // addi x1,x1,2
        dut.mem_inst.mem[2]  = 32'h00108133; // add x2,x1,x1 (EX wins over MEM)
        dut.mem_inst.mem[3]  = 32'h06308013; // addi x0,x1,99 (ignore rd=x0)
        dut.mem_inst.mem[4]  = 32'h00900193; // addi x3,x0,9
        dut.mem_inst.mem[5]  = 32'h00600213; // addi x4,x0,6
        dut.mem_inst.mem[6]  = 32'h004182b3; // add x5,x3,x4 (MEM and EX)
        dut.mem_inst.mem[7]  = 32'h00502023; // sw x5,0(x0)
        dut.mem_inst.mem[8]  = 32'h00002303; // lw x6,0(x0)
        dut.mem_inst.mem[9]  = 32'h001303b3; // add x7,x6,x1 (load-use and fallback)
        dut.mem_inst.mem[10] = 32'h06300413; // addi x8,x0,99
        dut.mem_inst.mem[11] = 32'h00002403; // lw x8,0(x0)
        dut.mem_inst.mem[12] = 32'h00140493; // addi x9,x8,1 (do not forward older x8)
        dut.mem_inst.mem[13] = 32'h00002503; // lw x10,0(x0)
        dut.mem_inst.mem[14] = 32'h00a02223; // sw x10,4(x0) (load-to-store)
        dut.mem_inst.mem[15] = 32'h00402583; // lw x11,4(x0)
        dut.mem_inst.mem[16] = 32'h00001617; // auipc x12,1 (PC=0x40)
        dut.mem_inst.mem[17] = 32'h008006ef; // jal x13,+8 (link=0x48)
        dut.mem_inst.mem[18] = 32'h00202223; // wrong-path sw; must not reach MEM
        dut.mem_inst.mem[19] = 32'h00168713; // addi x14,x13,1
        dut.mem_inst.mem[20] = 32'h05d00793; // addi x15,x0,93 (odd target)
        dut.mem_inst.mem[21] = 32'h000787e7; // jalr x15,0(x15) (link=0x58)
        dut.mem_inst.mem[22] = 32'h06300813; // wrong-path addi x16,x0,99
        dut.mem_inst.mem[23] = 32'h00178893; // addi x17,x15,1
        dut.mem_inst.mem[24] = 32'h0000006f; // jal x0,0 (stop here)

        repeat (2) @(negedge clk);
        rst = 0;
        repeat (80) @(negedge clk);
        check_reg(0, 0);
        check_reg(1, 7);
        check_reg(2, 14);
        check_reg(3, 9);
        check_reg(4, 6);
        check_reg(5, 15);
        check_reg(6, 15);
        check_reg(7, 22);
        check_reg(8, 15);
        check_reg(9, 16);
        check_reg(10, 15);
        check_reg(11, 15);
        check_reg(12, 'h1040);
        check_reg(13, 'h48);
        check_reg(14, 'h49);
        check_reg(15, 'h58);
        check_reg(16, 0);
        check_reg(17, 'h59);
        if (dut.u_mem_data.mem[1] !== 32'd15)
            $fatal(1, "Wrong-path store changed memory word 1");
        $display("PASS: forwarding, load-use, load-to-store, AUIPC, JAL/JALR and flush");
        $finish;
    end
endmodule
