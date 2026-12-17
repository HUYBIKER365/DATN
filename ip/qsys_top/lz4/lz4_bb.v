module lz4 (
		input  wire        clk,               //                   clock.clk
		input  wire [3:0]  avs_address,       //          avalon_slave_0.address
		input  wire        avs_read,          //                        .read
		input  wire        avs_write,         //                        .write
		input  wire [31:0] avs_writedata,     //                        .writedata
		input  wire [3:0]  avs_byteenable,    //                        .byteenable
		output wire [31:0] avs_readdata,      //                        .readdata
		output wire        avs_waitrequest,   //                        .waitrequest
		input  wire        rst_n,             //              reset_sink.reset_n
		input  wire [31:0] asi_data,          //   avalon_streaming_sink.data
		input  wire        asi_valid,         //                        .valid
		output wire        asi_ready,         //                        .ready
		output wire [1:0]  aso_empty,         // avalon_streaming_source.empty
		output wire [31:0] aso_data,          //                        .data
		output wire        aso_valid,         //                        .valid
		input  wire        aso_ready,         //                        .ready
		output wire        aso_startofpacket, //                        .startofpacket
		output wire        aso_endofpacket,   //                        .endofpacket
		output wire        irq                //        interrupt_sender.irq
	);
endmodule

