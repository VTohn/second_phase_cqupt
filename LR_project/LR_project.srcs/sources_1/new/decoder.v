`timescale 1ns / 1ps

// ------------------ ID（译码）------------------
// 功能    : 拆指令字段、生成立即数、产生控制信号
// 支持指令: R 型(add/sub/and/or)、I 型(addi/lw)、S 型(sw)、B 型(beq)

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
               output reg         alu_src,     // ALU 第二操作数：0=rs2，1=立即数
               output reg         mem_write,   
               output reg         mem_read,    
               output reg         branch,      
               output reg  [1:0]  alu_op       // 00=ADD, 01=SUB(用于比较), 10=R 型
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
            alu_op     = 2'b00;

            case(instr[6:0])            
                // R 型：add / sub / and / or
                7'b0110011: begin
                    reg_write = 1'b1;
                    alu_op    = 2'b10;
                end

                // I 型运算：addi
                7'b0010011: begin
                    reg_write = 1'b1;
                    alu_src   = 1'b1;
                    alu_op    = 2'b00;
                    imm       = {{20{instr[31]}}, instr[31:20]};
                    //I 型立即数是 有符号 12 位
                end

                // I 型加载：lw
                7'b0000011: begin
                    reg_write = 1'b1;
                    alu_src   = 1'b1;   //rd, imm(rs1)
                    mem_read  = 1'b1;
                    alu_op    = 2'b00;
                    imm       = {{20{instr[31]}}, instr[31:20]};
                end

                // S 型存储：sw
                7'b0100011: begin
                    
                    mem_write = 1'b1;
                    alu_src   = 1'b1;   // sw 地址 = rs1 + imm
                    alu_op    = 2'b00;  //rs2, imm(rs1)
                    imm       = {{20{instr[31]}}, instr[31:25], instr[11:7]};
                    //S 型立即数是 有符号 12 位
                end

                // B 型分支：beq
                7'b1100011: begin
                    branch = 1'b1;
                    alu_op = 2'b01;   // 做减法，rs1 - rs2=0（zero零标志 被置为1）
                                      // imm[12|11|10:5|4:1|0] = instr[31|7|30:25|11:8|0]
                    imm    = {{19{instr[31]}}, instr[31], instr[7],
                          instr[30:25], instr[11:8], 1'b0};
                    //B 型立即数是 有符号 13 位
                end

                default: begin
                  // 未支持指令按 NOP 处理
                  //opcode 不匹配任何已实现的指令时， 把所有控制信号保持默认值（清 0）
                end
            endcase
    end

endmodule
