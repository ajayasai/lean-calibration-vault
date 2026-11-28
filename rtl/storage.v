// One physical calibration row and its two closed-nesting savepoints.
module cal_row (
    input  wire [12:0] base, outer, inner,
    input  wire [1:0]  depth,
    input  wire [2:0]  act,
    input  wire        hit_a, hit_b,
    input  wire [12:0] new_a, new_b, flip_mask, repair,
    output wire [12:0] nb, no, ni
);
    wire at_base = depth == 2'd0;
    wire at_outer = depth == 2'd1;
    wire at_inner = depth == 2'd2;
    wire push = act == 3'd1;
    wire commit = act == 3'd2;
    wire pop = commit || act == 3'd3;

    wire pair_write = act == 3'd4 && (hit_a || hit_b);
    wire flip_write = act == 3'd5 && hit_a;
    wire scrub_write = act == 3'd6 && hit_a;
    wire write_row = pair_write || flip_write || scrub_write;
    wire [12:0] visible = at_outer ? outer : at_inner ? inner : base;
    wire [12:0] replacement = pair_write ? (hit_a ? new_a : new_b)
                            : flip_write ? visible ^ flip_mask
                                         : repair;

    assign nb = at_outer && commit ? outer
              : at_base && write_row ? replacement : base;
    assign no = at_base && push ? base
              : at_outer && pop ? 13'd0
              : at_inner && commit ? inner
              : at_outer && write_row ? replacement : outer;
    assign ni = at_outer && push ? outer
              : at_inner && pop ? 13'd0
              : at_inner && write_row ? replacement : inner;
endmodule
