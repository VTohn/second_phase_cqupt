module decoder (input [31:0] instr, output reg [5:0] opcode, output reg [4:0] rs, rt, rd, output reg [15:0] imm);
    always @(*) begin
        opcode = instr[6:0]; //提取操作码
        if(opcode == 7'b0000011 || opcode == 7'b0010011 || opcode == 7'b1100111) begin //I型指令
            rs = instr[19:15];
            rt = instr[11:7];
            imm = instr[31:20];
        end else if(opcode == 7'b0100011) begin //S型指令
            rs = instr[19:15];
            rt = instr[11:7];
            imm = {instr[31:25], instr[11:7]};
        end else if(opcode == 7'b1100011) begin //B型指令
            rs = instr[19:15];
            rt = instr[24:20];
            imm = {instr[31], instr[7], instr[30:25], instr[11:8]};
        end else if(opcode == 7'b0110111 || opcode == 7'b0010111) begin //U型指令
            rs = 5'b0;
            rt = instr[11:7];
            imm = instr[31:12];
        end else if(opcode == 7'b1101111) begin //J型指令
            rs = 5'b0;
            rt = instr[11:7];
            imm = {instr[31], instr[19:12], instr[20], instr[30:21]};
        end else begin //R型指令
            rs = instr[19:15];
            rt = instr[24:20];
            rd = instr[11:7];
        endz 

        if(type == 2'b00||2'b01||)


    end
endmodule