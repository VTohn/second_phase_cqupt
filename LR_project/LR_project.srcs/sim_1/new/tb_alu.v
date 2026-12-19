`timescale 1ns / 1ps

// Module Name: tb_alu
// 功能： ALU 单元测试台 －－ 覆盖 alu.v 全部运算分支及 zero 标志
//      纯组合逻辑，无需时钟；给输入 -> 等 10ns -> 比对输出

module tb_alu();

    reg  [31:0] a, b;
    reg  [2:0]  alu_op;
    reg  [2:0]  funct3;
    reg  [6:0]  funct7;

    wire [31:0] out;
    wire        zero;

    alu u_alu(.a(a), .b(b),
              .alu_op(alu_op),
              .funct3(funct3), .funct7(funct7),
              .out(out), .zero(zero)
              );

   integer errors;

    initial begin
        errors = 0;
        funct3 = 3'b000;
        funct7 = 7'b0000000;

        //===== 测试 1：存储地址加法 10 + 5 = 15 =====
        alu_op = 3'b000;
        a      = 32'd10; 
        b      = 32'd5;
        #10;                 //等10ns，让电路稳定传输
        if (out == 32'd15) begin
            $display("测试1 加法 通过");
        end else begin
            $display("测试1 加法 失败：期望 15,实际 %d", out);
            errors = errors + 1;
        end

        // ===== 测试 2：存储地址加法 5 + (-5) = 0，此时 zero 等于 1 =====
        alu_op = 3'b000;
        a      = 32'd5;
        b      = 32'hFFFFFFFB;
        #10;
        if ((out == 32'd0) && (zero == 1'b1)) begin
            $display("测试2 加出零    通过(zero=1)");
        end else begin
            $display("测试2 加出零    失败: out=%h zero=%b", out, zero);
            errors = errors + 1;
        end

        // ===== 测试 3：分支减法 9 - 9 = 0，zero 应该等于 1（beq 判相等就靠它） =====
        alu_op = 3'b001;
        a = 32'd9;
        b = 32'd9;
        #10;
        if ((out == 32'd0) && (zero == 1'b1)) begin
            $display("测试3 相减为零  通过(zero=1)");
        end else begin
            $display("测试3 相减为零  失败: out=%h zero=%b", out, zero);
            errors = errors + 1;
        end

        // ===== 测试 4：R 型加法 3 + 4 = 7 =====
        // alu_op=010 表示 R 型指令，具体做什么由 funct3/funct7 决定
        alu_op = 3'b010;
        a = 32'd3;
        b = 32'd4;
        funct3 = 3'b000;     // 000 表示加法/减法
        funct7 = 7'b0000000; // funct7 第 5 位是 0 -> 加法
        #10;
        if (out == 32'd7) begin
            $display("测试4 R型加法   通过");
        end else begin
            $display("测试4 R型加法   失败: 期望7 , 实际 %d", out);
            errors = errors + 1;
        end

        // ===== 测试 5：R 型减法 3 - 4 = -1（十六进制 FFFFFFFF） =====
        alu_op = 3'b010;
        a = 32'd3;
        b = 32'd4;
        funct3 = 3'b000;
        funct7 = 7'b0100000; // funct7 第 5 位是 1 -> 减法
        #10;
        if (out == 32'hFFFFFFFF) begin
            $display("测试5 R型减法   通过");
        end else begin
            $display("测试5 R型减法   失败：期望 FFFFFFF, 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 6：按位与 F0F0F0F0 & 0F0F0F0F = 00000000 =====
        alu_op = 3'b010;
        a = 32'hF0F0F0F0;
        b = 32'h0F0F0F0F;
        funct3 = 3'b111;     // 111 表示与
        funct7 = 7'b0000000;
        #10;
        if ((out == 32'h0) && (zero == 1'b1)) begin
            $display("测试6 按位与    通过(zero=1)");
        end else begin
            $display("测试6 按位与    失败: out=%h zero=%b", out, zero);
            errors = errors + 1;
        end

        // ===== 测试 7：按位或 5 | 3 = 7 =====
        alu_op = 3'b010;
        a = 32'd5;
        b = 32'd3;
        funct3 = 3'b110;     // 110 表示或
        #10;
        if (out == 32'd7) begin
            $display("测试7 按位或    通过");
        end else begin
            $display("测试7 按位或    失败：期望 7, 实际 %d", out);
            errors = errors + 1;
        end

        // ===== 测试 8：R型异或 xor  F0F0 ^ 0F0F = FFFF =====
        alu_op = 3'b010;
        a = 32'hF0F0F0F0;
        b = 32'h0F0F0F0F;
        funct3 = 3'b100;     // 100 表示 xor
        funct7 = 7'b0000000;
        #10;
        if (out == 32'hFFFFFFFF) begin
            $display("测试8 R型异或    通过");
        end else begin
            $display("测试8 R型异或    失败: 期望 FFFFFFFF, 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 9：R型有符号比较 slt(正数比较) =====
        alu_op = 3'b010;
        a = 32'd6;
        b = 32'd3;
        funct3 = 3'b010;     // 010 表示 slt
        funct7 = 7'b0000000;
        #10;
        if (out == 32'd0) begin
            $display("测试9 有符号比较  通过(输出 0)");
        end else begin
            $display("测试9 有符号比较  失败：期望 0, 实际 %b", out);
            errors = errors + 1;
        end

        // ===== 测试 10：R型有符号比较 slt(混合比较) -1<3 ? 32'd1 : 32'd0  =====
        alu_op = 3'b010;
        a = 32'hFFFFFFFF;
        b = 32'd3;
        funct3 = 3'b010;     // 010 表示 slt
        funct7 = 7'b0000000;
        #10;
        if (out == 32'd1) begin
            $display("测试10 有符号比较  通过(输出 1)");
        end else begin
            $display("测试10 有符号比较  失败：期望 1, 实际 %b", out);
            errors = errors + 1;
        end

        // ===== 测试 11：R型无符号比较 sltu =====
        alu_op = 3'b010;
        a = 32'd6;
        b = 32'd3;
        funct3 = 3'b011;     // 011 表示 sltu
        funct7 = 7'b0000000;
        #10;
        if (out == 32'd0) begin
            $display("测试11 无符号比较  通过(输出 0)");
        end else begin
            $display("测试11 无符号比较  失败：期望 0, 实际 %b", out);
            errors = errors + 1;
        end

        // ===== 测试 12：R型左移 sll  1 << 4 = 16 =====
        alu_op = 3'b010;
        a = 32'd1;
        b = 32'd4;
        funct3 = 3'b001;     // 001 表示 sll
        funct7 = 7'b0000000;
        #10;
        if (out == 32'd16) begin
            $display("测试12 R型左移 sll 通过");
        end else begin
            $display("测试12 R型左移 sll 失败: 期望 16, 实际 %d", out);
            errors = errors + 1;
        end

        // ===== 测试 13：R型逻辑右移 srl  32'h80000000 >> 1 = 40000000 =====
        alu_op = 3'b010;
        a = 32'h80000000;
        b = 32'd1;
        funct3 = 3'b101;     // 101 表示 srl/sra
        funct7 = 7'b0000000; // funct7[5]=0 -> 逻辑右移(不管符号，高位补0)
        #10;
        if (out == 32'h40000000) begin
            $display("测试13 R型逻辑右移 通过");
        end else begin
            $display("测试13 R型逻辑右移 失败: 期望 40000000(h), 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 14：R型算术右移 sra  80000000(h) >>> 1 = C0000000 =====
        alu_op = 3'b010;
        a = 32'h80000000;    //a=32'b100...00(高位为1，负数)
        b = 32'd1;
        funct3 = 3'b101;
        funct7 = 7'b0100000; // funct7[5]=1 -> 算术右移(高位补符号位)
        #10;
        if (out == 32'hC0000000) begin
            $display("测试14 R型算术右移 通过");
        end else begin
            $display("测试14 R型算术右移 失败: 期望 C0000000, 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 15：I型加法 addi  =====
        alu_op = 3'b011;       //  011 = I型运算
        a = 32'd10;
        b = 32'd5;            // I型里 b 端口就是符号扩展后的立即数
        funct3 = 3'b000;      // 000 表示 addi
        funct7 = 7'b0000000;  // addi 不用 funct7，写上避免残留旧值
        #10;
        if (out == 32'd15) begin
            $display("测试15 I型加法 addi 通过");
        end else begin
            $display("测试15 I型加法 addi 失败: 期望 15, 实际 %d", out);
            errors = errors + 1;
        end
        
        // ===== 测试 16：I型有符号比较 slti  -1 < 1 为真，输出 1 =====
        alu_op = 3'b011;
        a = 32'hFFFFFFFF;    // 有符号看是 -1
        b = 32'd1;
        funct3 = 3'b010;     // 010 表示 slti
        funct7 = 7'b0000000;
        #10;
        if (out == 32'd1) begin
            $display("测试16 I型有符号比较 slti 通过");
        end else begin
            $display("测试16 I型有符号比较 slti 失败: 期望 1, 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 17：I型无符号比较 sltiu  FFFFFFFF < 1 为假，输出 0 =====
        alu_op = 3'b011;
        a = 32'hFFFFFFFF;    // 无符号看是很大的正数
        b = 32'd1;
        funct3 = 3'b011;     // 011 表示 sltiu
        funct7 = 7'b0000000;
        #10;
        if (out == 32'd0) begin
            $display("测试17 I型无符号比较 sltiu 通过");
        end else begin
            $display("测试17 I型无符号比较 sltiu 失败: 期望 0, 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 18：I型异或 xori  F0F0F0F0 ^ 0F0F0F0F = FFFFFFFF =====
        alu_op = 3'b011;
        a = 32'hF0F0F0F0;
        b = 32'h0F0F0F0F;
        funct3 = 3'b100;     // 100 表示 xori
        funct7 = 7'b0000000;
        #10;
        if (out == 32'hFFFFFFFF) begin
            $display("测试18 I型异或 xori 通过");
        end else begin
            $display("测试18 I型异或 xori 失败: 期望 FFFFFFFF, 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 19：I型按位或 ori  F0F0F0F0 | 0F0F0F0F = FFFFFFFF =====
        alu_op = 3'b011;
        a = 32'hF0F0F0F0;
        b = 32'h0F0F0F0F;
        funct3 = 3'b110;     // 110 表示 ori
        funct7 = 7'b0000000;
        #10;
        if (out == 32'hFFFFFFFF) begin
            $display("测试19 I型按位或 ori 通过");
        end else begin
            $display("测试19 I型按位或 ori 失败: 期望 FFFFFFFF, 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 20：I型按位与 andi  F0F0F0F0 & 0F0F0F0F = 0 =====
        alu_op = 3'b011;
        a = 32'hF0F0F0F0;
        b = 32'h0F0F0F0F;
        funct3 = 3'b111;     // 111 表示 andi
        funct7 = 7'b0000000;
        #10;
        if (out == 32'd0) begin
            $display("测试20 I型按位与 andi 通过");
        end else begin
            $display("测试20 I型按位与 andi 失败: 期望 0, 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 21：I型左移 slli  1 << 4 = 16 =====
        alu_op = 3'b011;
        a = 32'd1;
        b = 32'd4;           // 移位量取立即数低5位
        funct3 = 3'b001;     // 001 表示 slli
        funct7 = 7'b0000000;
        #10;
        if (out == 32'd16) begin
            $display("测试21 I型左移 slli 通过");
        end else begin
            $display("测试21 I型左移 slli 失败: 期望 16, 实际 %d", out);
            errors = errors + 1;
        end

        // ===== 测试 22：I型逻辑右移 srli  =====
        alu_op = 3'b011;
        a = 32'h80000000;
        b = 32'd1;
        funct3 = 3'b101;
        funct7 = 7'b0000000; // funct7[5]=0 -> srli
        #10;
        if (out == 32'h40000000) begin
            $display("测试22 I型逻辑右移 通过");
        end else begin
            $display("测试22 I型逻辑右移 失败: 期望 40000000, 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 23：I型算术右移 srai (alu_op=011) =====
        alu_op = 3'b011;
        a = 32'h80000000;
        b = 32'd1;
        funct3 = 3'b101;
        funct7 = 7'b0100000; // funct7[5]=1 -> srai
        #10;
        if (out == 32'hC0000000) begin
            $display("测试23 I型算术右移 通过");
        end else begin
            $display("测试23 I型算术右移 失败: 期望 C0000000, 实际 %h", out);
            errors = errors + 1;
        end

        // ===== 测试 24：非法操作码 alu_op=111，应该输出 0 =====
        alu_op = 3'b111;
        a = 32'd5;
        b = 32'd3;
        #10;
        if (out == 32'd0) begin
            $display("测试24 非法操作  通过(输出 0)");
        end else begin
            $display("测试24 非法操作  失败：期望 0, 实际 %h", out);
            errors = errors + 1;
        end
        if (errors == 0)
            $display("==== 全部测试通过 ====");
        else
            $display("==== 有 %0d 个测试失败 ====", errors);


        $finish; 
    end

endmodule