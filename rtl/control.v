// Decode a command using the two ECC-decoded operands from the selected view.
module cal_eval (
    input wire [2:0] op,
    input wire [1:0] depth,
    input wire alias_addr,
    input wire [7:0] a_data,
    input wire [1:0] a_stat,
    input wire [7:0] b_data,
    input wire [1:0] b_stat,
    input wire [7:0] expect_a,
    input wire [7:0] expect_b,
    output wire [2:0] act,
    output wire [1:0] ndepth,
    output wire [10:0] reply
);
    localparam [2:0] READ_WORK=0, READ_LIVE=1, PUSH=2, COMMIT=3,
                     ABORT_TX=4, CAS2=5, FLIP=6, SCRUB=7;
    localparam [2:0] OK=0, CORRECTED=1, UNCORRECTABLE=2,
                     COMPARE_MISS=3, ILLEGAL=4, ALIAS_ERR=5;
    wire invalid_depth = depth == 2'd3;
    wire begin_ok = op == PUSH && depth != 2'd2;
    wire end_cmd = op == COMMIT || op == ABORT_TX;
    wire end_ok = end_cmd && depth != 2'd0;
    wire read_cmd = op == READ_WORK || op == READ_LIVE;
    wire pair_due = a_stat[1] || b_stat[1];
    wire pair_matches = a_data == expect_a && b_data == expect_b;
    wire pair_ok = op == CAS2 && !alias_addr && !pair_due && pair_matches;
    wire [2:0] pair_status = alias_addr ? ALIAS_ERR :
                             pair_due ? UNCORRECTABLE :
                             !pair_matches ? COMPARE_MISS :
                             (a_stat[0] || b_stat[0]) ? CORRECTED : OK;
    wire [2:0] read_status = a_stat[1] ? UNCORRECTABLE :
                             a_stat[0] ? CORRECTED : OK;
    wire [2:0] status = invalid_depth ? ILLEGAL :
                        (read_cmd || op == SCRUB) ? read_status :
                        op == CAS2 ? pair_status :
                        ((op == PUSH && !begin_ok) || (end_cmd && !end_ok)) ? ILLEGAL : OK;
    wire has_data = !invalid_depth && (read_cmd || op == SCRUB) && !a_stat[1];

    assign act = invalid_depth ? 3'd0 :
                 begin_ok ? 3'd1 :
                 end_ok ? (op == COMMIT ? 3'd2 : 3'd3) :
                 pair_ok ? 3'd4 :
                 op == FLIP ? 3'd5 :
                 (op == SCRUB && a_stat == 2'd1) ? 3'd6 : 3'd0;
    assign ndepth = invalid_depth ? depth :
                    begin_ok ? depth + 2'd1 :
                    end_ok ? depth - 2'd1 : depth;
    assign reply = {status, has_data ? a_data : 8'd0};
endmodule

// All decisions refer to the old queue. A full queue may pop and append together.
module cal_queue (
    input wire rst,
    input wire [1:0] count,
    input wire [10:0] head,
    input wire [10:0] tail,
    input wire valid,
    input wire ready,
    input wire [10:0] reply,
    output wire accept,
    output wire out_valid,
    output wire [10:0] out_data,
    output wire [1:0] ncount,
    output wire [10:0] nhead,
    output wire [10:0] ntail,
    output wire in_ready
);
    wire flush = rst || count == 2'd3;
    wire full = count == 2'd2;
    wire pop = out_valid && ready;
    assign out_valid = !flush && count != 2'd0;
    assign out_data = out_valid ? head : 11'd0;
    assign in_ready = !flush && (!full || pop);
    assign accept = valid && in_ready;
    assign ncount = flush ? 2'd0 :
                    accept && !pop ? count + 2'd1 :
                    !accept && pop ? count - 2'd1 : count;
    assign nhead = flush ? 11'd0 :
                   out_valid && !pop ? head :
                   full && pop ? tail :
                   accept ? reply : 11'd0;
    assign ntail = flush ? 11'd0 :
                   full && !pop ? tail :
                   accept && out_valid && (full || !pop) ? reply : 11'd0;
endmodule
