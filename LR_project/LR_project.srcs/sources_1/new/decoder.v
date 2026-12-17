`timescale 1ns / 1ps

// ------------------ ID（译码）------------------
// 功能    : 拆指令字段、生成立即数、产生控制信号
// 支持指令: R 型(add/sub/and/or)、I 型(addi/lw)、S 型(sw)、B 型(beq)

//
// ===================== alu_op 编码大纲（3 位）=====================
// 编码   类型       代表指令                 ALU 运算
// 000    I(加载)    lw                      加法 -> 访存地址 rs1 + imm
// 000    S          sw                      加法 -> 访存地址 rs1 + imm
// 001    B          beq                     减法 -> rs1 - rs2，zero 判跳转
// 010    R          add / sub / and / or    由 funct3 + funct7 细分
// 011    I(运算)    addi / slti / xori ...   由 funct3 细分
// 100    U(预留)    lui / auipc             待实现：lui 送立即数，auipc 算 pc + imm
// 101    J(预留)    jal                     待实现：需 pc+4 写回与目标地址跳转
// 110    -          未使用                  保留
// 111    非法       未匹配指令               输出 0（等价于 NOP）
// ------------------------------------------------------------------
// ==================================================================

module decoder(input  wire [31:0] instr,     //来自id

               //------------------ 指令字段 ------------------
               output wire [6:0]  opcode,
               output wire [2:0]  funct3,
               output wire [6:0]  funct7,
               output wire [4:0]  rs1,
               output wire [4:0]  rs2,
               output wire [4:0]  rd,

               output reg  [31:0] imm,

               //------------------ 控制信号 ------------------ 
               output reg         reg_write,  
               output reg         alu_src,     
               output reg         mem_write,   
               output reg         mem_read,    
               output reg         branch,      
               output reg  [2:0]  alu_op      
               );

   // ---------------- 指令字段切分（连续赋值） ----------------
    assign opcode = instr[6:0];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign rd     = instr[11:7];
    assign funct3 = instr[14:12];
    assign funct7 = instr[31:25];

    // ---------------- 立即数与控制信号 ----------------
    always @(*) begin
            imm        = 32'b0;
            reg_write  = 1'b0;
            alu_src    = 1'b0;
            mem_write  = 1'b0;
            mem_read   = 1'b0;
            branch     = 1'b0;
            alu_op     = 3'b000;

            case(instr[6:0])            
                // R 型：add / sub / and / or
                7'b0110011: begin
                    reg_write = 1'b1;
                    alu_op    = 3'b010;
                end

                // I 型运算：addi / slti / sltiu / xori / ori / andi （立即数算术、逻辑与比较）
                // slli(移位)
                // 7 条指令 opcode 相同，靠 funct3 区分
                7'b0010011: begin
                    reg_write = 1'b1;
                    alu_src   = 1'b1;
                    alu_op    = 3'b011;   // 011 = I 型运算，ALU 再按 funct3 细分
                    imm       = {{20{instr[31]}}, instr[31:20]};
                    //I 型立即数是 有符号 12 位
                end

                // I 型加载：lw
                7'b0000011: begin
                    reg_write = 1'b1;
                    alu_src   = 1'b1;   //rd, imm(rs1)
                    mem_read  = 1'b1;
                    alu_op    = 3'b000;
                    imm       = {{20{instr[31]}}, instr[31:20]};
                end

                // S 型存储：sw
                7'b0100011: begin
                    
                    mem_write = 1'b1;
                    alu_src   = 1'b1;   // sw 地址 = rs1 + imm
                    alu_op    = 3'b000;  //rs2, imm(rs1)
                    imm       = {{20{instr[31]}}, instr[31:25], instr[11:7]};
                    //S 型立即数是 有符号 12 位
                end

                // B 型分支：beq
                7'b1100011: begin
                    branch = 1'b1;
                    alu_op = 3'b001;   // 做减法，rs1 - rs2=0（zero零标志 被置为1）
                                      // imm[12|11|10:5|4:1|0] = instr[31|7|30:25|11:8|0]
                    imm    = {{19{instr[31]}}, instr[31], instr[7],
                          instr[30:25], instr[11:8], 1'b0};
                    //B 型立即数是 有符号 13 位
                end

                default: begin
                  // 未支持指令按 NOP 处理，不写寄存器、不访存
                  //机器码 0 在 RISC-V 里正好是一条 NOP
                end
            endcase
    end

endmodule
