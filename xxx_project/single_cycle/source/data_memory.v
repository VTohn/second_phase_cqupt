module data_memory (
    input             clk,
    input      [31:0] addr,
    input      [31:0] data_in,
    input             mem_read,
    input             mem_write,
    input      [2:0]  funct3,
    output reg [31:0] data_out
);
    reg [7:0] memory [0:4095];
    always @(posedge clk) begin
        if (mem_write) begin
            case (funct3)
                3'b000:  // SB
                    memory[addr[11:0]] <= data_in[7:0];

                3'b001: begin  // SH
                    memory[addr[11:0]]     <= data_in[7:0];
                    memory[addr[11:0] + 1] <= data_in[15:8];
                end

                3'b010, 3'b011: begin  // SW
                    memory[addr[11:0]]     <= data_in[7:0];
                    memory[addr[11:0] + 1] <= data_in[15:8];
                    memory[addr[11:0] + 2] <= data_in[23:16];
                    memory[addr[11:0] + 3] <= data_in[31:24];
                end

                default: begin
                    memory[addr[11:0]]     <= data_in[7:0];
                    memory[addr[11:0] + 1] <= data_in[15:8];
                    memory[addr[11:0] + 2] <= data_in[23:16];
                    memory[addr[11:0] + 3] <= data_in[31:24];
                end
            endcase
        end
    end

    wire [7:0] b0 = memory[addr[11:0]];
    wire [7:0] b1 = memory[addr[11:0] + 1];
    wire [7:0] b2 = memory[addr[11:0] + 2];
    wire [7:0] b3 = memory[addr[11:0] + 3];

    always @(*) begin
        case (funct3)
            3'b000:  data_out = {{24{b0[7]}}, b0};       // LB
            3'b001:  data_out = {{16{b1[7]}}, b1, b0};   // LH
            3'b010:  data_out = {b3, b2, b1, b0};        // LW
            3'b100:  data_out = {24'b0, b0};             // LBU
            3'b101:  data_out = {16'b0, b1, b0};         // LHU
            default: data_out = {b3, b2, b1, b0};        // 默认 LW
        endcase
    end

endmodule