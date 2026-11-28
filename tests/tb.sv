module tb;
    reg clk = 0;
    reg rst, cmd_valid, rsp_ready;
    reg [2:0] op;
    reg [3:0] addr_a, addr_b;
    reg [7:0] expect_a, expect_b, value_a, value_b;
    reg [12:0] flip_mask;
    wire cmd_ready, rsp_valid;
    wire [10:0] rsp_data;
    calibration_vault dut (.*);

    reg [58:0] inputs;
    reg [12:0] pins;
    reg [649:0] expected;
    wire [649:0] stored = {dut.base_q, dut.outer_q, dut.inner_q,
                           dut.depth_q, dut.count_q, dut.head_q, dut.tail_q};
    integer fd, fields, cycle = 0, blocked = 0, full_replacements = 0;
    reg [7:0] accepted_ops = 0;
    reg [7:0] response_codes = 0;
    reg [2:0] cas_depths = 0;
    reg stalled = 0;
    reg [10:0] held_reply = 0;

    initial begin
        fd = $fopen("vectors.txt", "r");
        if (!fd) $fatal(1, "missing vectors.txt");
        fields = $fscanf(fd, "%h %h %h", inputs, pins, expected);
        while (fields == 3) begin
            {rst, cmd_valid, rsp_ready, op, addr_a, addr_b,
             expect_a, expect_b, value_a, value_b, flip_mask} = inputs;
            #1;
            if ({cmd_ready, rsp_valid, rsp_data} !== pins)
                $fatal(1, "cycle %0d op %0d response pins %h expected %h", cycle, op,
                       {cmd_ready, rsp_valid, rsp_data}, pins);
            if (!rst && stalled && (!rsp_valid || rsp_data !== held_reply))
                $fatal(1, "cycle %0d stalled response changed", cycle);
            stalled = rsp_valid && !rsp_ready;
            held_reply = rsp_data;
            if (cmd_ready && cmd_valid) begin
                accepted_ops[op] = 1;
                if (dut.count_q == 2 && rsp_ready) full_replacements = full_replacements + 1;
                if (op == 5 && dut.action == 4) cas_depths[dut.depth_q] = 1;
            end
            if (!rst && cmd_valid && !cmd_ready) blocked = blocked + 1;
            if (rsp_valid && rsp_ready) response_codes[rsp_data[10:8]] = 1;
            clk = 1;
            #1;
            if (stored !== expected)
                $fatal(1, "cycle %0d op %0d post-edge state %h expected %h", cycle, op, stored, expected);
            clk = 0;
            #1;
            cycle = cycle + 1;
            fields = $fscanf(fd, "%h %h %h", inputs, pins, expected);
        end
        if (!$feof(fd) || accepted_ops != 8'hFF || response_codes != 8'h3F ||
            cas_depths != 3'b111 || blocked == 0 || full_replacements == 0)
            $fatal(1, "bad vectors or missing command, status, depth or FIFO coverage");
        $fclose(fd);
        $display("Matched Lean on %0d cycles; %0d backpressured commands; %0d full pop+push edges",
                 cycle, blocked, full_replacements);
        $finish;
    end
endmodule
