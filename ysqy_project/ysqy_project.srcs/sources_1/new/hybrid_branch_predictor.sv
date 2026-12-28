`timescale 1ns/1ps
module hybrid_branch_predictor #(
    parameter bit PIPELINED_TRAIN = 1'b0,
    parameter bit BALANCED_CACHE_SUM = 1'b0
) (
    input  logic        clk, rst,
    input  logic [31:0] predict_pc_i,
    output logic        predict_taken_o,
    output logic        predict_use_local_o,
    // {global_history[3:0], local_history[1:0], global_taken, global_weak}
    output logic [7:0]  predict_context_o,
    input  logic        update_valid_i,
    input  logic [31:0] update_pc_i,
    input  logic        update_taken_i,
    input  logic [7:0]  update_context_i
);
    localparam logic signed [8:0] THRESHOLD = 9'sd12;
    typedef logic signed [5:0] weight_t;
    typedef logic signed [2:0] counter_t;
    weight_t weights [0:31][0:4];
    // Each entry stores {taken, weak}; no full sum in the lookup path.
    logic [31:0] global_lut [0:31];
    logic [3:0] global_history;
    logic [1:0] local_history [0:31];
    counter_t local_pht [0:31][0:3];

    logic [4:0] read_row, write_row;
    logic [1:0] local_hist, global_prediction;
    logic train_global;
    counter_t local_counter;
    weight_t next_weights [0:4];
    logic [31:0] next_global_lut;
    weight_t cache_weights [0:4];
    logic cache_valid;
    logic [4:0] cache_row;

    function automatic logic [4:0] pc_hash(input logic [31:0] pc);
        return pc[6:2] ^ pc[11:7] ^ pc[16:12] ^ pc[21:17] ^ pc[26:22] ^ pc[31:27];
    endfunction

    function automatic weight_t weight_step(input weight_t w, input logic up);
        if (up) return (w == 6'sd31) ? w : w + 6'sd1;
        return (w == 6'sh20) ? w : w - 6'sd1;
    endfunction

    function automatic counter_t counter_step(input counter_t c, input logic up);
        if (up) return (c == 3'sd3) ? c : c + 3'sd1;
        return (c == -3'sd3) ? c : c - 3'sd1;
    endfunction

    assign read_row  = pc_hash(predict_pc_i);
    assign write_row = pc_hash(update_pc_i);
    assign local_hist = local_history[read_row];
    assign local_counter = local_pht[read_row][local_hist];
    assign global_prediction = global_lut[read_row][{global_history, 1'b0} +: 2];
    assign predict_use_local_o = (local_counter == 3'sd3) || (local_counter == -3'sd3);
    assign predict_taken_o = predict_use_local_o ? !local_counter[2] : global_prediction[1];
    assign predict_context_o = {global_history, local_hist, global_prediction};

    // Train the global component using its own prediction, not the mux output.
    assign train_global = (update_context_i[1] != update_taken_i) || update_context_i[0];

    // Stage 1: compute an update from the latest committed weights.
    always_comb begin
        next_weights[0] = weight_step(weights[write_row][0], update_taken_i);
        for (int k = 0; k < 4; k++)
            next_weights[k+1] = weight_step(weights[write_row][k+1],
                                               update_taken_i == update_context_i[k+4]);
    end

    generate if (PIPELINED_TRAIN) begin : g_train_pipe
        // Stage 2 uses the actual weights produced by this update, not a
        // later re-read of the same row. Accept one update on every clock.
        always_ff @(posedge clk) begin
            if (rst) cache_valid <= 1'b0;
            else begin
                cache_valid <= update_valid_i && train_global;
                if (update_valid_i && train_global) begin
                    cache_row <= write_row;
                    for (int k = 0; k < 5; k++) cache_weights[k] <= next_weights[k];
                end
            end
        end
    end else begin : g_train_single
        assign cache_valid = update_valid_i && train_global;
        assign cache_row = write_row;
        for (genvar k = 0; k < 5; k++) begin : g_weights
            assign cache_weights[k] = next_weights[k];
        end
    end endgenerate

    always_comb begin
        for (int h = 0; h < 16; h++) begin
            // Five terms, each up to magnitude 32: signed 9 bits are needed.
            logic signed [8:0] score, term;
            logic signed [8:0] partial_a, partial_b;
            score = 9'($signed(cache_weights[0]));
            if (BALANCED_CACHE_SUM) begin
                // Each pair depends on only two history bits; the four values
                // per pair can be shared across the 16 cached predictions.
                partial_a = (h[0] ? 9'($signed(cache_weights[1])) : -9'($signed(cache_weights[1])))
                          + (h[1] ? 9'($signed(cache_weights[2])) : -9'($signed(cache_weights[2])));
                partial_b = (h[2] ? 9'($signed(cache_weights[3])) : -9'($signed(cache_weights[3])))
                          + (h[3] ? 9'($signed(cache_weights[4])) : -9'($signed(cache_weights[4])));
                score = (score + partial_a) + partial_b;
            end else begin
                for (int k = 0; k < 4; k++) begin
                    term = 9'($signed(cache_weights[k+1]));
                    score = h[k] ? score + term : score - term;
                end
            end
            next_global_lut[2*h +: 2] = {!score[8],
                (score >= -THRESHOLD) && (score <= THRESHOLD)};
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            global_history <= '0;
            for (int r = 0; r < 32; r++) begin
                local_history[r] <= '0;
                global_lut[r] <= '1; // score=0: taken and weak for all histories
                for (int k = 0; k < 5; k++) weights[r][k] <= '0;
                for (int h = 0; h < 4; h++) local_pht[r][h] <= '0;
            end
        end else begin
            if (cache_valid) global_lut[cache_row] <= next_global_lut;
            if (update_valid_i) begin
                global_history <= {global_history[2:0], update_taken_i};
                // Shift the latest row history, but train the prediction-time slot.
                local_history[write_row] <= {local_history[write_row][0], update_taken_i};
                local_pht[write_row][update_context_i[3:2]] <=
                    counter_step(local_pht[write_row][update_context_i[3:2]], update_taken_i);
                if (train_global)
                    for (int k = 0; k < 5; k++) weights[write_row][k] <= next_weights[k];
            end
        end
    end
endmodule
