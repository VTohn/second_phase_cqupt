`timescale 1ns/1ps
module tb_mem_wb_reg;

reg clk;
reg rst;
reg flush;
reg hold;
reg valid_in;
reg [31:0] wb_data_in;
reg [4:0] rd_addr_in;
reg reg_write_in;

wire valid_out;
wire [31:0] wb_data_out;
wire [4:0] rd_addr_out;
wire reg_write_out;

mem_wb_reg mem_wb_reg_inst (
    .clk(clk),
    .rst(rst),
    .flush(flush),
    .hold(hold),
    .valid_in(valid_in),
    .wb_data_in(wb_data_in),
    .rd_addr_in(rd_addr_in),
    .reg_write_in(reg_write_in),
    .valid_out(valid_out),
    .wb_data_out(wb_data_out),
    .rd_addr_out(rd_addr_out),
    .reg_write_out(reg_write_out)
);

initial clk = 0;
always #5 clk = ~clk;

integer errors = 0;

task tick;
    begin
        @(posedge clk);
        #1;
    end
endtask

task expect_out;
    input e_valid;
    input [31:0] e_wb_data;
    input [4:0] e_rd_addr;
    input e_reg_write;
    input [127:0] name;
    begin
        if (valid_out !== e_valid || wb_data_out !== e_wb_data ||
            rd_addr_out !== e_rd_addr || reg_write_out !== e_reg_write) begin
            $display("FAIL [%0s] got: valid=%b wb_data=%h rd=%d reg_write=%b",
                     name, valid_out, wb_data_out, rd_addr_out, reg_write_out);
            errors = errors + 1;
        end else begin
            $display("PASS [%0s] valid=%b wb_data=%h rd=%d rw=%b", name, valid_out, wb_data_out, rd_addr_out, reg_write_out);
        end
    end
endtask

initial begin
    rst = 0; flush = 0; hold = 0;
    valid_in = 0; wb_data_in = 0; rd_addr_in = 0; reg_write_in = 0;
    #1;
    expect_out(1'b0, 32'h0000_0000, 5'd0, 1'b0, "reset_async");

    rst = 1;
    valid_in = 1; wb_data_in = 32'hCAFE_BABE; rd_addr_in = 5'd21; reg_write_in = 1;
    tick;
    expect_out(1'b1, 32'hCAFE_BABE, 5'd21, 1'b1, "load_1");

    valid_in = 0; wb_data_in = 32'h1357_9BDF; rd_addr_in = 5'd6; reg_write_in = 1;
    tick;
    expect_out(1'b0, 32'h1357_9BDF, 5'd6, 1'b1, "load_2");

    hold = 1;
    valid_in = 1; wb_data_in = 32'hDEADBEEF; rd_addr_in = 5'd31; reg_write_in = 0;
    tick;
    expect_out(1'b0, 32'h1357_9BDF, 5'd6, 1'b1, "hold_keep");

    tick;
    expect_out(1'b0, 32'h1357_9BDF, 5'd6, 1'b1, "hold_keep_2");

    hold = 0;
    valid_in = 1; wb_data_in = 32'hCAFE_BABE; rd_addr_in = 5'd21; reg_write_in = 1;
    tick;
    expect_out(1'b1, 32'hCAFE_BABE, 5'd21, 1'b1, "load_after_hold");

    flush = 1; valid_in = 0; wb_data_in = 32'h11111111;
    tick;
    expect_out(1'b0, 32'hCAFE_BABE, 5'd21, 1'b0, "flush_ctrl0");

    hold = 1;
    tick;
    expect_out(1'b0, 32'hCAFE_BABE, 5'd21, 1'b0, "flush_beats_hold");

    flush = 0; hold = 0;
    valid_in = 1; wb_data_in = 32'h0000_1234; rd_addr_in = 5'd3; reg_write_in = 0;
    tick;
    expect_out(1'b1, 32'h0000_1234, 5'd3, 1'b0, "load_after_flush");

    wb_data_in = 32'hFFFFFFFF;
    #1;
    expect_out(1'b1, 32'h0000_1234, 5'd3, 1'b0, "before_edge_hold");

    rst = 0;
    #1;
    expect_out(1'b0, 32'h0000_0000, 5'd0, 1'b0, "async_reset2");

    if (errors == 0)
        $display("ALL TESTS PASSED");
    else
        $display("%0d TEST(S) FAILED", errors);

    $finish;
end

endmodule