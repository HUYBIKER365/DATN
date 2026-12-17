module lz4_block_core (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start,
    input  wire [12:0] input_size,
    output wire        busy,
    output reg         done,
    input  wire [31:0] sink_data,
    input  wire        sink_valid,
    output wire        sink_ready,
    output wire [31:0] source_data,
    output wire        source_valid,
    input  wire        source_ready,
    output wire        source_sop,
    output wire        source_eop,
    output wire [1:0]  source_empty,
    output reg  [15:0] output_size,   // compressed bytes already transferred
    output reg  [31:0] cycles
);
    localparam [1:0] S_IDLE = 2'd0, S_LOAD = 2'd1, S_SEARCH = 2'd2, S_EMIT = 2'd3;
    localparam [2:0] P_TOKEN = 3'd0, P_LEXT = 3'd1, P_LIT = 3'd2, P_OFF = 3'd3, P_MEXT = 3'd4;

    reg [1:0]  state;
    reg [2:0]  ph;
    reg [12:0] n, pos, anchor, candidate, match_len, max_len, iss, rp;
    reg [10:0] nw, wl;
    reg [12:0] literal_len, literal_ptr, literal_left, ext_left, offset;
    reg        final_seq, matching, res_v, fin;
    // search pipeline
    reg        v1, v2, v3, cv3, byp_v;
    reg [12:0] p1, p2, p3, c3;
    reg [9:0]  h2;
    reg [31:0] wa2, wa3;
    reg [17:0] byp_d;
    // hash generation tag
    reg [4:0]  gen;
    reg        dirty, do_clear;
    reg [10:0] clear_idx;
    // output packer
    reg [63:0] ob;
    reg [3:0]  cnt;
    reg [1:0]  rotA, rotB;

    assign busy       = (state != S_IDLE);
    assign sink_ready = (state == S_LOAD) && rst_n && (wl != nw);
    wire in_xfer      = sink_valid && sink_ready;

    function [31:0] rot4(input [31:0] raw, input [1:0] r);
        case (r)
            2'd0: rot4 = raw;
            2'd1: rot4 = {raw[7:0],  raw[31:8]};
            2'd2: rot4 = {raw[15:0], raw[31:16]};
            default: rot4 = {raw[23:0], raw[31:24]};
        endcase
    endfunction

    // ------------------------------------------------------------ data banks
    reg  [12:0] a_byte, b_byte;
    wire [9:0]  a_ba = a_byte[11:2], b_ba = b_byte[11:2];
    wire [1:0]  a_lo = a_byte[1:0],  b_lo = b_byte[1:0];
    wire [7:0]  qa_k [0:3];
    wire [7:0]  qb_k [0:3];
    genvar k;
    generate for (k = 0; k < 4; k = k + 1) begin : bk
        (* ramstyle = "M20K, no_rw_check" *) reg [7:0] ma [0:1023];
        (* ramstyle = "M20K, no_rw_check" *) reg [7:0] mb [0:1023];
        reg [7:0] qa, qb;
        wire [9:0] aa = a_ba + ((a_lo > k) ? 10'd1 : 10'd0);
        wire [9:0] ab = b_ba + ((b_lo > k) ? 10'd1 : 10'd0);
        always @(posedge clk) begin
            if (in_xfer) begin
                ma[wl[9:0]] <= sink_data[8*k +: 8];
                mb[wl[9:0]] <= sink_data[8*k +: 8];
            end
            qa <= ma[aa];
            qb <= mb[ab];
        end
        assign qa_k[k] = qa;
        assign qb_k[k] = qb;
    end endgenerate
    wire [31:0] qa_raw = {qa_k[3], qa_k[2], qa_k[1], qa_k[0]};
    wire [31:0] qb_raw = {qb_k[3], qb_k[2], qb_k[1], qb_k[0]};
    wire [31:0] wa = rot4(qa_raw, rotA);
    wire [31:0] wb = rot4(qb_raw, rotB);

    // ------------------------------------------------------------ hash stage
    (* ramstyle = "M20K, no_rw_check" *) reg [17:0] hash_table [0:1023];
    reg [17:0] ram_q;
    wire [9:0]  h1  = wa[9:0] ^ wa[21:12] ^ wa[31:22];
    wire [17:0] hq  = byp_v ? byp_d : ram_q;
    wire [12:0] c2  = hq[12:0] - 13'd1;
    wire cvalid2 = v2 && (hq[12:0] != 13'd0) && (hq[17:13] == gen) && (c2 < p2);

    wire sch      = (state == S_SEARCH) && !matching;
    wire hit      = sch && v3 && cv3 && (wb == wa3);
    wire wr2      = sch && v2 && !hit;
    wire fin_pipe = sch && v3 && !hit && (p3 + 13'd12 >= n);
    wire fetch_en = sch && (rp + 13'd12 <= n);

    wire hash_clr = (state == S_LOAD) && !clear_idx[10];
    wire hash_we  = rst_n && (hash_clr || wr2);
    wire [9:0]  hash_waddr = hash_clr ? clear_idx[9:0] : h2;
    wire [17:0] hash_wdata = hash_clr ? 18'd0 : {gen, p2 + 13'd1};
    always @(posedge clk) begin
        if (hash_we) hash_table[hash_waddr] <= hash_wdata;
        ram_q <= hash_table[h1];
    end

    // ------------------------------------------------------------ match extend (4 B/clk)
    wire        m_act   = (state == S_SEARCH) && matching;
    wire [31:0] xr      = wa ^ wb;
    wire        full    = (xr == 32'd0);
    wire [1:0]  nb      = (xr[7:0] != 0) ? 2'd0 : (xr[15:8] != 0) ? 2'd1 :
                          (xr[23:16] != 0) ? 2'd2 : 2'd3;
    wire        res_ok  = m_act && res_v;
    wire [13:0] len_raw = {1'b0, match_len} + (full ? 14'd4 : {12'd0, nb});
    wire        at_max  = (len_raw >= {1'b0, max_len});
    wire        m_fin   = res_ok && (!full || at_max);
    wire [12:0] len_nx  = at_max ? max_len : len_raw[12:0];
    wire        issue_ok = m_act && (iss < max_len) && !m_fin;

    // ------------------------------------------------------------ emit / packer
    wire [12:0] match_code = match_len - 13'd4;
    wire [3:0]  token_hi = (literal_len >= 13'd15) ? 4'd15 : literal_len[3:0];
    wire [3:0]  token_lo = final_seq ? 4'd0 : (match_code >= 13'd15 ? 4'd15 : match_code[3:0]);
    wire        pk_room  = !fin && (cnt <= 4'd4);
    wire        push     = (state == S_EMIT) && pk_room;
    wire [12:0] lit_chunk = (literal_left >= 13'd4) ? 13'd4 : literal_left;
    wire [12:0] lit_nx    = (push && ph == P_LIT) ? (literal_ptr + lit_chunk) : literal_ptr;

    reg [2:0]  push_n;
    reg [31:0] push_d;
    reg        push_last;
    always @* begin
        push_n = 3'd0; push_d = 32'd0; push_last = 1'b0;
        case (ph)
            P_TOKEN: begin push_n = 3'd1; push_d = {24'd0, token_hi, token_lo};
                           push_last = final_seq && (literal_len == 13'd0); end
            P_LEXT, P_MEXT: begin push_n = 3'd1;
                           push_d = {24'd0, (ext_left >= 13'd255) ? 8'd255 : ext_left[7:0]}; end
            P_LIT:   begin push_n = lit_chunk[2:0]; push_d = wa;
                           push_last = final_seq && (literal_left <= 13'd4); end
            P_OFF:   begin push_n = 3'd2; push_d = {16'd0, 3'd0, offset[12:8], offset[7:0]}; end
            default: ;
        endcase
    end
    wire [31:0] pd_m = push_d & (32'hFFFFFFFF >> {(3'd4 - push_n), 3'b000});

    assign source_valid = rst_n && ((cnt >= 4'd4) || (fin && cnt != 4'd0));
    assign source_data  = ob[31:0];
    assign source_eop   = source_valid && fin && (cnt <= 4'd4);
    assign source_empty = (source_eop && cnt < 4'd4) ? (2'd0 - cnt[1:0]) : 2'd0;
    assign source_sop   = source_valid && (output_size == 16'd0);
    wire out_xfer = source_valid && source_ready;
    wire [3:0]  popn  = out_xfer ? ((cnt >= 4'd4) ? 4'd4 : cnt) : 4'd0;
    wire [3:0]  dcnt  = cnt - popn;
    wire [63:0] ob_nx = (ob >> {popn, 3'b000}) | (push ? ({32'd0, pd_m} << {dcnt, 3'b000}) : 64'd0);

    // ------------------------------------------------------------ transitions into SEARCH
    wire load_exit = (state == S_LOAD) &&
                     ((wl == nw) || (in_xfer && (wl + 11'd1 == nw))) &&
                     (clear_idx[10] || clear_idx == 11'd1023);
    wire emit_end  = push && ((ph == P_OFF && match_len < 13'd19) ||
                              (ph == P_MEXT && ext_left < 13'd255));
    wire to_search = load_exit || emit_end;
    wire [12:0] sp_next = (state == S_LOAD) ? 13'd0 : (pos + match_len);
    wire [12:0] anc_nx  = (state == S_EMIT) ? sp_next : anchor;
    wire early_final    = (n < 13'd13) || (sp_next + 13'd12 > n);
    wire fin_now        = fin_pipe || (to_search && early_final);

    always @* begin
        a_byte = 13'd0; b_byte = 13'd0;
        if (state == S_SEARCH) begin
            if (matching) begin a_byte = pos + iss; b_byte = candidate + iss; end
            else          begin a_byte = rp;        b_byte = c2; end
        end else if (state == S_EMIT) a_byte = lit_nx;
    end

    // ------------------------------------------------------------ sequential
    always @(posedge clk) begin
        if (!rst_n) begin
            state <= S_IDLE; ph <= P_TOKEN; done <= 1'b0;
            output_size <= 16'd0; cycles <= 32'd0;
            n <= 0; nw <= 0; wl <= 0; pos <= 0; anchor <= 0; candidate <= 0;
            match_len <= 0; max_len <= 0; iss <= 0; rp <= 0;
            literal_len <= 0; literal_ptr <= 0; literal_left <= 0;
            ext_left <= 0; offset <= 0; final_seq <= 0; matching <= 0;
            res_v <= 0; fin <= 0; v1 <= 0; v2 <= 0; v3 <= 0; cv3 <= 0; byp_v <= 0;
            gen <= 0; dirty <= 1'b1; do_clear <= 0; clear_idx <= 11'h400;
            ob <= 0; cnt <= 0; rotA <= 0; rotB <= 0;
        end else begin
            done <= 1'b0;
            if (busy) cycles <= cycles + 1'b1;
            output_size <= output_size + popn;
            rotA <= a_byte[1:0]; rotB <= b_byte[1:0];
            v1 <= 1'b0; v2 <= 1'b0; v3 <= 1'b0; res_v <= 1'b0; byp_v <= 1'b0;
            ob <= ob_nx;
            cnt <= cnt - popn + (push ? {1'b0, push_n} : 4'd0);
            if (push && push_last) fin <= 1'b1;

            case (state)
                S_IDLE: if (start) begin
                    n <= input_size; nw <= (input_size + 13'd3) >> 2; wl <= 0;
                    anchor <= 0; output_size <= 0; cycles <= 0;
                    ob <= 0; cnt <= 0; fin <= 0;
                    gen <= gen + 1'b1;
                    if (dirty || gen == 5'd31) begin
                        do_clear <= 1'b1; clear_idx <= 0; dirty <= 1'b0;
                    end else begin do_clear <= 1'b0; clear_idx <= 11'h400; end
                    state <= S_LOAD;
                end

                S_LOAD: begin
                    if (!clear_idx[10]) clear_idx <= clear_idx + 1'b1;
                    if (in_xfer) wl <= wl + 1'b1;
                end

                S_SEARCH: if (!matching) begin
                    if (fetch_en) rp <= rp + 1'b1;
                    v1 <= fetch_en; p1 <= rp;
                    v2 <= v1; p2 <= p1; h2 <= h1; wa2 <= wa;
                    byp_v <= wr2 && (h2 == h1);
                    byp_d <= {gen, p2 + 13'd1};
                    v3 <= v2; p3 <= p2; wa3 <= wa2; cv3 <= cvalid2; c3 <= c2;
                    if (hit) begin
                        matching <= 1'b1; pos <= p3; candidate <= c3;
                        match_len <= 13'd4; iss <= 13'd4; max_len <= n - 13'd5 - p3;
                        v1 <= 0; v2 <= 0; v3 <= 0; byp_v <= 0;
                    end
                end else begin
                    if (issue_ok) iss <= iss + 13'd4;
                    res_v <= issue_ok;
                    if (res_ok) match_len <= len_nx;
                end

                S_EMIT: if (push) begin
                    case (ph)
                        P_TOKEN: if (literal_len >= 13'd15) begin
                                     ext_left <= literal_len - 13'd15; ph <= P_LEXT;
                                 end else ph <= (literal_left != 0) ? P_LIT : P_OFF;
                        P_LEXT:  if (ext_left >= 13'd255) ext_left <= ext_left - 13'd255;
                                 else ph <= (literal_left != 0) ? P_LIT : P_OFF;
                        P_LIT:   begin
                                     literal_ptr  <= literal_ptr + lit_chunk;
                                     literal_left <= literal_left - lit_chunk;
                                     if (literal_left <= 13'd4) ph <= P_OFF;
                                 end
                        P_OFF:   if (match_len >= 13'd19) begin
                                     ext_left <= match_len - 13'd19; ph <= P_MEXT;
                                 end
                        P_MEXT:  if (ext_left >= 13'd255) ext_left <= ext_left - 13'd255;
                        default: ;
                    endcase
                end
            endcase

            // ---- overrides (later assignments win)
            if (m_fin) begin                      // SEARCH(match) -> EMIT
                final_seq <= 1'b0;
                literal_len <= pos - anchor; literal_ptr <= anchor;
                literal_left <= pos - anchor; offset <= pos - candidate;
                ph <= P_TOKEN; matching <= 1'b0; state <= S_EMIT;
            end
            if (to_search) begin
                pos <= sp_next; rp <= sp_next; matching <= 1'b0;
                v1 <= 0; v2 <= 0; v3 <= 0; byp_v <= 0;
                if (state == S_EMIT) anchor <= sp_next;
                state <= S_SEARCH;
            end
            if (fin_now) begin
                final_seq <= 1'b1;
                literal_len <= n - anc_nx; literal_ptr <= anc_nx;
                literal_left <= n - anc_nx;
                ph <= P_TOKEN; matching <= 1'b0; state <= S_EMIT;
            end
            if (out_xfer && source_eop) begin state <= S_IDLE; done <= 1'b1; end
        end
    end
endmodule