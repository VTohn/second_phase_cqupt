`timescale 1ns / 1ps

// Module Name: tb_alu
// ���ܣ� ALU ��Ԫ����̨ ���� ���� add / sub / and / or �� zero ��־
//      ������߼�������ʱ�ӣ������� -> �� 1ns -> �ȶ����

module tb_alu();

    reg  [31:0] a, b;
    reg  [1:0]  alu_op;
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

        //===== ���� 1���ӷ� 10 + 5 = 15 =====
        alu_op = 2'b00;
        a = 32'd10; 
        b = 32'd5;
        #10;                 //��10ns���õ�·�ȶ�����
        if (out == 32'd15) begin
            $display("����1 �ӷ� ͨ��");
        end else begin
            $display("����1 �ӷ� ʧ�ܣ����� 15,ʵ�� %0d", out);
            errors = errors + 1;
        end

        // ===== ���� 2��5 + (-5) = 0����ʱ zero ���� 1 =====
        alu_op = 2'b00;
        a = 32'd5;
        b = 32'hFFFFFFFB;
        #10;
        if ((out == 32'd0) && (zero == 1'b1)) begin
            $display("����2 �ӳ���    ͨ��(zero=1)");
        end else begin
            $display("����2 �ӳ���    ʧ��: out=%h zero=%b", out, zero);
            errors = errors + 1;
        end

        // ===== ���� 3��9 - 9 = 0��zero Ӧ�õ��� 1��beq ����ȾͿ����� =====
        alu_op = 2'b01;
        a = 32'd9;
        b = 32'd9;
        #10;
        if ((out == 32'd0) && (zero == 1'b1)) begin
            $display("����3 ���Ϊ��  ͨ��(zero=1)");
        end else begin
            $display("����3 ���Ϊ��  ʧ��: out=%h zero=%b", out, zero);
            errors = errors + 1;
        end

        // ===== ���� 4��R �ͼӷ� 3 + 4 = 7 =====
        // alu_op=10 ��ʾ R ��ָ�������ʲô�� funct3/funct7 ����
        alu_op = 2'b10;
        a = 32'd3;
        b = 32'd4;
        funct3 = 3'b000;     // 000 ��ʾ�ӷ�/����
        funct7 = 7'b0000000; // funct7 �� 5 λ�� 0 -> �ӷ�
        #10;
        if (out == 32'd7) begin
            $display("����4 R�ͼӷ�   ͨ��");
        end else begin
            $display("����4 R�ͼӷ�   ʧ��: ����7 , ʵ�� %0d", out);
            errors = errors + 1;
        end

        // ===== ���� 5��R �ͼ��� 3 - 4 = -1��ʮ������ FFFFFFFF�� =====
        alu_op = 2'b10;
        a = 32'd3;
        b = 32'd4;
        funct3 = 3'b000;
        funct7 = 7'b0100000; // funct7 �� 5 λ�� 1 -> ����
        #10;
        if (out == 32'hFFFFFFFF) begin
            $display("����5 R�ͼ���   ͨ��");
        end else begin
            $display("����5 R�ͼ���   ʧ�ܣ����� FFFFFFF, ʵ�� %h", out);
            errors = errors + 1;
        end

        // ===== ���� 6����λ�� F0F0F0F0 & 0F0F0F0F = 00000000 =====
        alu_op = 2'b10;
        a = 32'hF0F0F0F0;
        b = 32'h0F0F0F0F;
        funct3 = 3'b111;     // 111 ��ʾ��
        funct7 = 7'b0000000;
        #10;
        if ((out == 32'h0) && (zero == 1'b1)) begin
            $display("����6 ��λ��    ͨ��(zero=1)");
        end else begin
            $display("����6 ��λ��    ʧ��: out=%h zero=%b", out, zero);
            errors = errors + 1;
        end

        // ===== ���� 7����λ�� 5 | 3 = 7 =====
        alu_op = 2'b10;
        a = 32'd5;
        b = 32'd3;
        funct3 = 3'b110;     // 110 ��ʾ��
        #10;
        if (out == 32'd7) begin
            $display("����7 ��λ��    ͨ��");
        end else begin
            $display("����7 ��λ��    ʧ�ܣ����� ʮ���� 7, ʵ�� %0d", out);
            errors = errors + 1;
        end

        // ===== ���� 8���Ƿ������� alu_op=11��Ӧ����� 0 =====
        alu_op = 2'b11;
        a = 32'd5;
        b = 32'd3;
        #10;
        if (out == 32'd0) begin
            $display("����8 �Ƿ�����  ͨ��(��� 0)");
        end else begin
            $display("����8 �Ƿ�����  ʧ�ܣ����� 0, ʵ�� %h", out);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("==== ȫ������ͨ�� ====");
        else
            $display("==== �� %0d ������ʧ�� ====", errors);

        $finish; 
    end

endmodule