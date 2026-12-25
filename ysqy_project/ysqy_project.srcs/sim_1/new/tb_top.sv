`timescale 1ns / 1ps

module tb_top;
    logic        clk;
    logic        rst;


    logic [31:0] write_data_wb_v;
    logic [31:0] pc_output_v;
    logic [31:0] inst_data_if_v;

    logic [ 4:0] rs1_addr_id_v;
    logic [ 4:0] rs2_addr_id_v;
    logic [31:0] rs1_data_id_v;
    logic [31:0] rs2_data_id_v;
    logic [31:0] imm_data_id_v;

    logic [31:0] rs1_data_ex_v;
    logic [31:0] rs2_data_ex_v;
    logic [31:0] imm_data_ex_v;
    logic [31:0] alu_res_ex_v;
    logic [31:0] forward_rs1_data_v;
    logic [31:0] forward_rs2_data_v;
    logic        forward_rs1_flag_v;
    logic        forward_rs2_flag_v;


    riscv_top uut (
        .rst                (rst),
        .clk                (clk),
        .write_data_wb_v    (write_data_wb_v),
        .pc_output_v        (pc_output_v),
        .inst_data_if_v     (inst_data_if_v),
        .rs1_addr_id_v      (rs1_addr_id_v),
        .rs2_addr_id_v      (rs2_addr_id_v),
        .rs1_data_id_v      (rs1_data_id_v),
        .rs2_data_id_v      (rs2_data_id_v),
        .imm_data_id_v      (imm_data_id_v),
        .decode_signal_id_v (decode_signal_id_v),
        .rs1_data_ex_v      (rs1_data_ex_v),
        .rs2_data_ex_v      (rs2_data_ex_v),
        .imm_data_ex_v      (imm_data_ex_v),
        .alu_res_ex_v       (alu_res_ex_v),
        .forward_rs1_data_v (forward_rs1_data_v),
        .forward_rs2_data_v (forward_rs2_data_v),
        .forward_rs1_flag_v (forward_rs1_flag_v),
        .forward_rs2_flag_v (forward_rs2_flag_v),
        .decode_signal_ex_v (decode_signal_ex_v),
        .rd_addr_wb_v       (),
        .decode_signal_mem_v()
    );

    initial begin
        clk = 0;
        forever #3.125 clk = ~clk;
    end

    /*    always @(negedge clk) begin
        $display("pc:%08h，inst:%08h，regfine:%p", pc_output_v, inst_data_if_v,
                 uut.u_regfiles.registers);
    end


    initial begin
        rst = 1;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;
        #5000;
        $finish;
    end
    */
    initial begin
        rst = 1;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        repeat (10000) begin
            @(negedge clk);

            if (uut.u_mem_data.mem[96] == 32'h600d600d) begin
                $display("PASS!");
                $display("sum  = %h", uut.u_mem_data.mem[97]);
                $display("hash = %h", uut.u_mem_data.mem[98]);
                $finish;
            end

            if (uut.u_mem_data.mem[96] == 32'hbad0bad0) begin
                $fatal(1, "FAIL: incorrect result");
            end
        end

        $fatal(1, "TIMEOUT: program did not finish");
    end
endmodule
