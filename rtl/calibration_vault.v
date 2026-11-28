// The live calibration table and two fully copied speculative versions.
module calibration_vault (
    input  wire        clk, rst, cmd_valid, rsp_ready,
    input  wire [2:0]  op,
    input  wire [3:0]  addr_a, addr_b,
    input  wire [7:0]  expect_a, expect_b, value_a, value_b,
    input  wire [12:0] flip_mask,
    output wire        cmd_ready, rsp_valid,
    output wire [10:0] rsp_data
);
    reg [207:0] base_q, outer_q, inner_q;
    reg [1:0] depth_q, count_q;
    reg [10:0] head_q, tail_q;

    // Row 0 is the least significant 13-bit field. Fixed slices avoid
    // arithmetic on the address and give a four-level read multiplexer.
    function [12:0] pick_row;
        input [207:0] plane;
        input [3:0] addr;
        reg [103:0] half;
        reg [51:0] quarter;
        reg [25:0] pair;
        begin
            half = addr[3] ? plane[207:104] : plane[103:0];
            quarter = addr[2] ? half[103:52] : half[51:0];
            pair = addr[1] ? quarter[51:26] : quarter[25:0];
            pick_row = addr[0] ? pair[25:13] : pair[12:0];
        end
    endfunction

    wire [207:0] working_plane = depth_q == 2'd1 ? outer_q
                               : depth_q == 2'd2 ? inner_q : base_q;
    wire [12:0] selected_a = pick_row(op == 3'd1 ? base_q : working_plane, addr_a);
    wire [12:0] selected_b = pick_row(working_plane, addr_b);
    wire [7:0] data_a, data_b;
    wire [1:0] stat_a, stat_b;
    wire [12:0] encoded_a, encoded_b, repair_word;

    cal_decode dec_a (.code(selected_a), .data(data_a), .status(stat_a));
    cal_decode dec_b (.code(selected_b), .data(data_b), .status(stat_b));
    cal_encode enc_a (.data(value_a), .code(encoded_a));
    cal_encode enc_b (.data(value_b), .code(encoded_b));
    cal_encode enc_repair (.data(data_a), .code(repair_word));

    wire [2:0] action;
    wire [1:0] next_depth;
    wire [10:0] reply;
    cal_eval control (
        .op(op), .depth(depth_q), .alias_addr(addr_a == addr_b),
        .a_data(data_a), .a_stat(stat_a), .b_data(data_b), .b_stat(stat_b),
        .expect_a(expect_a), .expect_b(expect_b),
        .act(action), .ndepth(next_depth), .reply(reply)
    );

    wire accept;
    wire [1:0] next_count;
    wire [10:0] next_head, next_tail;
    cal_queue responses (
        .rst(rst), .count(count_q), .head(head_q), .tail(tail_q),
        .valid(cmd_valid), .ready(rsp_ready), .reply(reply),
        .accept(accept), .out_valid(rsp_valid), .out_data(rsp_data),
        .ncount(next_count), .nhead(next_head), .ntail(next_tail),
        .in_ready(cmd_ready)
    );

    wire [2:0] enabled_action = accept ? action : 3'd0;
    wire [207:0] base_d, outer_d, inner_d;
    genvar idx;
    generate for (idx = 0; idx < 16; idx = idx + 1) begin : rows
        localparam [3:0] row_addr = idx;
        cal_row cell_row (
            .base(base_q[13*idx +: 13]), .outer(outer_q[13*idx +: 13]),
            .inner(inner_q[13*idx +: 13]), .depth(depth_q), .act(enabled_action),
            .hit_a(addr_a == row_addr), .hit_b(addr_b == row_addr),
            .new_a(encoded_a), .new_b(encoded_b), .flip_mask(flip_mask), .repair(repair_word),
            .nb(base_d[13*idx +: 13]), .no(outer_d[13*idx +: 13]), .ni(inner_d[13*idx +: 13])
        );
    end endgenerate

    always @(posedge clk) begin
        base_q <= rst ? 208'd0 : base_d;
        outer_q <= rst ? 208'd0 : outer_d;
        inner_q <= rst ? 208'd0 : inner_d;
        depth_q <= rst ? 2'd0 : accept ? next_depth : depth_q;
        count_q <= next_count;
        head_q <= next_head;
        tail_q <= next_tail;
    end
endmodule
