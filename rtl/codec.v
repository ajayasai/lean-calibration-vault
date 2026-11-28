// Shortened extended Hamming code, even parity. Wire bit 0 is Hamming position 1.
module cal_encode(input wire [7:0] data, output wire [12:0] code);
    wire p1 = data[0] ^ data[1] ^ data[3] ^ data[4] ^ data[6];
    wire p2 = data[0] ^ data[2] ^ data[3] ^ data[5] ^ data[6];
    wire p4 = data[1] ^ data[2] ^ data[3] ^ data[7];
    wire p8 = data[4] ^ data[5] ^ data[6] ^ data[7];
    wire [11:0] low = {data[7:4], p8, data[3:1], p4, data[0], p2, p1};
    // Expanding the four parity equations cancels the bits in positions 7 and 11.
    // Generate overall parity directly from the remaining six payload bits.
    wire overall = ((data[0] ^ data[1]) ^ (data[2] ^ data[4])) ^ (data[5] ^ data[7]);
    assign code = {overall, low};
endmodule

module cal_decode(input wire [12:0] code, output wire [7:0] data, output wire [1:0] status);
    wire [3:0] syndrome;
    assign syndrome[0] = code[0] ^ code[2] ^ code[4] ^ code[6] ^ code[8] ^ code[10];
    assign syndrome[1] = code[1] ^ code[2] ^ code[5] ^ code[6] ^ code[9] ^ code[10];
    assign syndrome[2] = code[3] ^ code[4] ^ code[5] ^ code[6] ^ code[11];
    assign syndrome[3] = code[7] ^ code[8] ^ code[9] ^ code[10] ^ code[11];
    wire odd = code[0] ^ code[1] ^ code[2] ^ code[3] ^ code[4] ^ code[5] ^
               code[6] ^ code[7] ^ code[8] ^ code[9] ^ code[10] ^ code[11] ^ code[12];
    wire absent = syndrome[3] & syndrome[2] & (syndrome[1] | syndrome[0]);
    wire uncorrectable = odd ? absent : syndrome != 4'd0;
    wire [7:0] raw_data = {code[11:8], code[6:4], code[2]};
    wire [7:0] flip_data = {syndrome == 4'd12, syndrome == 4'd11, syndrome == 4'd10,
                            syndrome == 4'd9, syndrome == 4'd7, syndrome == 4'd6,
                            syndrome == 4'd5, syndrome == 4'd3};
    assign data = uncorrectable ? 8'd0 : raw_data ^ (odd ? flip_data : 8'd0);
    assign status = uncorrectable ? 2'd2 : (odd ? 2'd1 : 2'd0);
endmodule
