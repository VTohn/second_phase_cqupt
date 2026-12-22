`timescale 1ns / 1ps

module board_top (
    input  wire  clk,
    input  wire  rst,          // CPU 复位，高有效
    output logic led_forward   // 假设 LED 高电平点亮
);

    (* MARK_DEBUG = "TRUE" *) wire [31:0] dbg_pc;
    (* MARK_DEBUG = "TRUE" *) wire        dbg_fwd_rs1;
    (* MARK_DEBUG = "TRUE" *) wire        dbg_fwd_rs2;
    (* MARK_DEBUG = "TRUE" *) wire [31:0] dbg_fwd_data_rs1;
    (* MARK_DEBUG = "TRUE" *) wire [31:0] dbg_fwd_data_rs2;

    riscv_top u_cpu (
        .clk                (clk),
        .rst                (rst),
        .pc_output_v        (dbg_pc),
        .forward_rs1_flag_v  (dbg_fwd_rs1),
        .forward_rs2_flag_v  (dbg_fwd_rs2),
        .forward_rs1_data_v  (dbg_fwd_data_rs1),
        .forward_rs2_data_v  (dbg_fwd_data_rs2)
    );

    // 前递标志可能只高一拍；出现过就让 LED 常亮，直到复位。
    always_ff @(posedge clk) begin
        if (rst)
            led_forward <= 1'b0;
        else if (dbg_fwd_rs1 || dbg_fwd_rs2)
            led_forward <= 1'b1;
    end

endmodule