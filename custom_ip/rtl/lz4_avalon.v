module lz4_avalon (
    input wire clk, input wire rst_n,
    input wire [3:0] avs_address, input wire avs_read, input wire avs_write,
    input wire [31:0] avs_writedata, input wire [3:0] avs_byteenable,
    output reg [31:0] avs_readdata, output wire avs_waitrequest,
    input wire [31:0] asi_data, input wire asi_valid, output wire asi_ready,
    output wire [31:0] aso_data, output wire aso_valid, input wire aso_ready,
    output wire aso_startofpacket, output wire aso_endofpacket, output wire [1:0] aso_empty,
    output wire irq
);
    reg [31:0] input_size;
    reg irq_enable, start_pulse, done_sticky, error_sticky;
    reg [7:0] error_code;

    wire core_busy, core_done, in_ready, out_valid, out_sop, out_eop;
    wire [31:0] out_data; wire [1:0] out_empty;
    wire [31:0] sink_word = {asi_data[7:0], asi_data[15:8], asi_data[23:16], asi_data[31:24]};
    wire [15:0] output_size;
    wire [31:0] cycles;

    wire active = core_busy || start_pulse;
    // Các lệnh ghi cấu hình
    wire ctrl_write = avs_write && avs_address == 0 && avs_byteenable == 4'hf;
    wire abort_cmd = ctrl_write && avs_writedata[1];
    wire core_rst_n = rst_n && !abort_cmd;

    // Không bao giờ khóa cứng bus HPS
    assign avs_waitrequest = 1'b0;

    // KẾT NỐI TRỰC TIẾP LUỒNG STREAMING (AVALON-ST)
    assign asi_ready = in_ready;
    assign aso_data = {out_data[7:0], out_data[15:8], out_data[23:16], out_data[31:24]};
    assign aso_valid = out_valid;
    assign aso_startofpacket = out_sop;
    assign aso_endofpacket = out_eop;
    assign aso_empty = out_empty;

    assign irq = irq_enable && (done_sticky || error_sticky);

    // Khởi tạo Lõi Nén
    lz4_block_core core (
        .clk(clk), .rst_n(core_rst_n), .start(start_pulse), .input_size(input_size[12:0]),
        .busy(core_busy), .done(core_done),
        // Kết nối thẳng tín hiệu sink/source vào luồng ST
        .sink_data(sink_word), .sink_valid(asi_valid), .sink_ready(in_ready),
        .source_data(out_data), .source_valid(out_valid), .source_ready(aso_ready),
        .source_sop(out_sop), .source_eop(out_eop), .source_empty(out_empty), .output_size(output_size), .cycles(cycles)
    );

    // Xử lý đọc thanh ghi Avalon-MM
    always @* begin
        avs_readdata = 0;
        case (avs_address)
            // Bit 8 (pio_mode) đã bị xóa, gán cứng bằng 0
            0: avs_readdata = {22'd0, irq_enable, 9'd0};
            // Bit 4 và 5 (Trạng thái PIO in/out) đã bị xóa, gán cứng bằng 0
            1: avs_readdata = {26'd0, out_eop && out_valid, 2'b00, error_sticky, done_sticky, active};
            2: avs_readdata = input_size;
            3: avs_readdata = {16'd0, output_size};
            // Địa chỉ 4 & 5 (Đọc/Ghi dữ liệu PIO) đã bị loại bỏ hoàn toàn
            6: avs_readdata = 32'h4c5a3402; // Magic Number LZ4
            7: avs_readdata = 32'd4096;     // Kích thước block tối đa
            8: avs_readdata = cycles;
            9: avs_readdata = {24'd0, error_code};
            default: begin end
        endcase
    end

    // Xử lý trạng thái và ghi thanh ghi
    always @(posedge clk) begin
        if (!core_rst_n) begin
            input_size <= 0; irq_enable <= 0; start_pulse <= 0;
            done_sticky <= 0; error_sticky <= 0; error_code <= 0;
        end else begin
            start_pulse <= 0;
            if (core_done) done_sticky <= 1;

            if (ctrl_write) begin
                // Xóa lỗi nếu ghi bit 2
                if (avs_writedata[2]) begin done_sticky <= 0; error_sticky <= 0; error_code <= 0; end
                
                // Kích hoạt Start nếu ghi bit 0
                if (avs_writedata[0]) begin
                    if (active) begin 
                        error_sticky <= 1; error_code <= 1; 
                    end
                    else if (input_size > 4096) begin 
                        error_sticky <= 1; error_code <= 2; 
                    end
                    else begin
                        irq_enable <= avs_writedata[9]; // Chỉ giữ lại cài đặt IRQ
                        start_pulse <= 1; done_sticky <= 0; error_sticky <= 0; error_code <= 0;
                    end
                end
            end

            // Ghi kích thước khối
            if (avs_write && avs_address == 2 && avs_byteenable == 4'hf) begin
                if (!active) input_size <= avs_writedata;
                else begin error_sticky <= 1; error_code <= 3; end
            end
        end
    end
endmodule