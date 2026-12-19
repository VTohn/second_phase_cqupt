`timescale 1ns / 1ps
`include "define.v"

// ------------------ ID（译码）------------------
// 功能    : 拆指令字段、产生控制信号
// 支持指令: R 型、I 型、S 型、B 型(beq)

// ===================== alu_op 编码大纲（3 位）=====================
// 编码   类型       代表指令                 ALU 运算
// 000    I(加载)    lw                      加法 -> 访存地址 rs1 + imm
// 000    S          sw                      加法 -> 访存地址 rs1 + imm
// 001    B          beq                     减法 -> rs1 - rs2，zero 判跳转
// 010    R          add / sub / and / or    由 funct3 + funct7 细分
// 011    I(运算)    addi / slti / xori ...   由 funct3 细分
// 100    U(预留)    lui / auipc             待实现：lui 送立即数，auipc 算 pc + imm
// 101    J(预留)    jal                     待实现：需 pc+4 写回与目标地址跳转
// 110    --         未使用                  待定 ( 内存排序、环境调用与断点，共 3 条 )
// 111    非法       未匹配指令               输出 0（等价于 NOP）
// ------------------------------------------------------------------

module decoder(input  wire [31:0] instr,     // 来自 IF_ID 级的指令

               //------------------ 指令字段 ------------------
               output wire [2:0]  funct3,
               output wire [6:0]  funct7,
               output wire [4:0]  rs1,
               output wire [4:0]  rs2,
               output wire [4:0]  rd,

               output wire [31:0] imm,  // 立即数由 imm_gen 模块产生

               //------------------ 控制信号 ------------------
               output reg         reg_write,
               output reg         alu_src,
               output reg         mem_write,
               output reg         mem_read,
               output reg         branch,
               output reg  [2:0]  alu_op,
               output reg         illegal      // 1 = 遇到不支持的指令（报警用）
               );

    wire [6:0] opcode;

    // ---------------- 指令字段切分（连续赋值） ----------------
    assign opcode = instr[6:0];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign rd     = instr[11:7];
    assign funct3 = instr[14:12];
    assign funct7 = instr[31:25];

    // ---------------- 立即数：交给独立模块生成 ----------------
    imm_gen u_imm_gen(.instr(instr),
                      .imm(imm));

    always @(*) begin
        // ---------------- 控制信号 ----------------
        // 先给所有输出赋默认值
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        mem_write  = 1'b0;
        mem_read   = 1'b0;
        branch     = 1'b0;
        alu_op     = `addr_type;
        illegal    = 1'b0;

        case (opcode)
            // R 型
            //算术：add / sub
            //逻辑： and / or
            //比较:slt / sltu
            //移位:sll / srl / sra
            `OP_R: begin
                reg_write = 1'b1;
                alu_op    = `R_type;
            end

            // I 型运算 (12 位立即数先符号扩展成 32 位)
            //算术:addi
            //比较：slti / sltiu
            //逻辑:xori / ori / andi
            //移位指令的 shamt 为 5 位：slli / srli / srai
            `OP_I_ARITH: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = `I_type;   // 011 = I 型运算，ALU 再按 funct3 细分
            end

            // I 型加载：lw
            `OP_LOAD: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;   // rd(地址) = rs1 + imm
                mem_read  = 1'b1;
                alu_op    = `addr_type;
            end

            // S 型存储：sw
            `OP_STORE: begin
                mem_write = 1'b1;
                alu_src   = 1'b1;   // rd(地址) = rs1 + imm
                alu_op    = `addr_type;
            end

            // B 型分支：beq
            `OP_BRANCH: begin
                branch = 1'b1;
                alu_op = `B_type;   // rs1 - rs2 = 0 ，zero置为1
            end

            default: begin
                // 不支持的指令：拉高 illegal 报警，并按 NOP 处理（不写寄存器、不访存）
                // 注意：复位和跳转冲刷时指令会被清零成 0，流水线的气泡
                if (instr != 32'b0) begin
                    illegal = 1'b1;
                    alu_op = `ILL_type;
                    $display("不支持的指令: %h", instr);
                end
            end
        endcase
    end

endmodule
