module decoder (input [31:0] instr, output reg [6:0] opcode, output reg [4:0] rs1, rs2, rd, output reg [31:0] imm);
    always @(*) begin
        opcode = instr[6:0]; //提取操作码
        rs1    = 5'b0;
        rs2    = 5'b0;
        rd     = 5'b0;
        imm    = 32'b0;
        if(opcode == 7'b0000011 || opcode == 7'b0010011 || opcode == 7'b1100111) begin //I型指令
            rs1 = instr[19:15];
            rd = instr[11:7];
            imm = {{20{instr[31]}}, instr[31:20]};
        end else if(opcode == 7'b0100011) begin //S型指令
            rs1 = instr[19:15];
                        rs2 = instr[24:20];
            imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
        end else if(opcode == 7'b1100011) begin //B型指令
            rs1 = instr[19:15];
            rs2 = instr[24:20];
            imm = {{19{instr[31]}}, instr[31], instr[7],instr[30:25], instr[11:8], 1'b0};
        end else if(opcode == 7'b0110111 || opcode == 7'b0010111) begin //U型指令
            rs1 = 5'b0;
            rd = instr[11:7];
            imm = {instr[31:12], 12'b0};
        end else if(opcode == 7'b1101111) begin //J型指令
            rs1 = 5'b0;
            rd = instr[11:7];
            imm = {{11{instr[31]}}, instr[31], instr[19:12],instr[20], instr[30:21], 1'b0};
        end else begin //R型指令
            rs1 = instr[19:15];
            rs2 = instr[24:20];
            rd = instr[11:7];
        end
    end

    
endmodule