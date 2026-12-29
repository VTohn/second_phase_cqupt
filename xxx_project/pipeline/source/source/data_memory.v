module data_memory (
    input             clk,
    input      [31:0] addr,
    input      [31:0] data_in,
    input             mem_read,
    input             mem_write,
    input      [2:0]  funct3,
    output reg [31:0] data_out
);
    // 256 字节，拆成 4 条 64×8 位的字节通道（每条通道只存 1 个字节）。
    // 每条通道只有 1 个写口和 1 个异步读口，便于 Vivado 推断成分布式 RAM。
    reg [7:0] mem0 [0:63];
    reg [7:0] mem1 [0:63];
    reg [7:0] mem2 [0:63];
    reg [7:0] mem3 [0:63];
    // 256 字节只用地址低 8 位：字地址是 addr[7:2]（64 个字），行内偏移是 addr[1:0]。
    wire [5:0] w0  = addr[7:2];
    wire [5:0] w1  = w0 + 6'd1;
    wire [1:0] off = addr[1:0];

    // 一次 store 可能跨越两个字。先把字节写掩码和数据左移进 8 字节窗口，
    // 再让每条字节通道根据偏移量决定写 w0 还是 w1；
    // 这样每条通道始终只有一个写地址。
    reg [7:0] store_mask;
    always @(*) begin
        case (funct3)
            3'b000:             store_mask = 8'b0000_0001; // SB：写 1 个字节
            3'b001:             store_mask = 8'b0000_0011; // SH：写 2 个字节
            3'b010, 3'b011:     store_mask = 8'b0000_1111; // SW：写 4 个字节
            default:            store_mask = 8'b0000_1111; // 默认按 SW 处理
        endcase
    end
    wire [7:0]  mask_bytes = store_mask << off;
    wire [63:0] din64      = {32'b0, data_in} << {off, 3'b000};
    wire       we0 = mem_write && (mask_bytes[0] || mask_bytes[4]);
    wire [5:0] wa0 = mask_bytes[0] ? w0 : w1;
    wire [7:0] wd0 = mask_bytes[0] ? din64[7:0]   : din64[39:32];
    wire       we1 = mem_write && (mask_bytes[1] || mask_bytes[5]);
    wire [5:0] wa1 = mask_bytes[1] ? w0 : w1;
    wire [7:0] wd1 = mask_bytes[1] ? din64[15:8]  : din64[47:40];
    wire       we2 = mem_write && (mask_bytes[2] || mask_bytes[6]);
    wire [5:0] wa2 = mask_bytes[2] ? w0 : w1;
    wire [7:0] wd2 = mask_bytes[2] ? din64[23:16] : din64[55:48];
    wire       we3 = mem_write && (mask_bytes[3] || mask_bytes[7]);
    wire [5:0] wa3 = mask_bytes[3] ? w0 : w1;
    wire [7:0] wd3 = mask_bytes[3] ? din64[31:24] : din64[63:56];
    always @(posedge clk) begin
        if (we0) mem0[wa0] <= wd0;
        if (we1) mem1[wa1] <= wd1;
        if (we2) mem2[wa2] <= wd2;
        if (we3) mem3[wa3] <= wd3;
    end

    // 要读出从 addr 开始的 4 字节窗口：每条通道按偏移量选择当前字 w0 或下一字 w1，
    // 拼成 8 字节窗口后，再按 off 右移，得到正确的 4 字节数据。
    wire [5:0] ra0 = (off == 2'd0) ? w0 : w1;
    wire [5:0] ra1 = (off <= 2'd1) ? w0 : w1;
    wire [5:0] ra2 = (off <= 2'd2) ? w0 : w1;
    wire [5:0] ra3 = w0;
    wire [7:0] r0 = mem0[ra0];
    wire [7:0] r1 = mem1[ra1];
    wire [7:0] r2 = mem2[ra2];
    wire [7:0] r3 = mem3[ra3];
    wire [31:0] v  = {r3, r2, r1, r0};
    wire [63:0] vv = {v, v} >> {off, 3'b000};
    wire [31:0] ld_data = vv[31:0];
    wire [7:0] b0 = ld_data[7:0];
    wire [7:0] b1 = ld_data[15:8];
    wire [7:0] b2 = ld_data[23:16];
    wire [7:0] b3 = ld_data[31:24];
    always @(*) begin
        case (funct3)
            3'b000: data_out = {{24{b0[7]}}, b0};       // LB：字节，符号扩展到 32 位
            3'b001: data_out = {{16{b1[7]}}, b1, b0};   // LH：半字，符号扩展到 32 位
            3'b010: data_out = {b3, b2, b1, b0};        // LW：整字（小端）
            3'b100: data_out = {24'b0, b0};             // LBU：字节，零扩展到 32 位
            3'b101: data_out = {16'b0, b1, b0};         // LHU：半字，零扩展到 32 位
            default: data_out = {b3, b2, b1, b0};       // 默认按 LW 处理
        endcase
    end
    // 仅供仿真用：测试平台通过 peek_byte 逐字节检查内存内容（不参与综合）。

endmodule