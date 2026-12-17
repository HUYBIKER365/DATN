module aes_xts (
		input  wire         clk,       //                   clock.clk
		input  wire         rst_n,     //              reset_sink.reset_n
		input  wire         valid_in,  //   avalon_streaming_sink.valid
		input  wire [127:0] data_in,   //                        .data
		output wire         ready_in,  //                        .ready
		output wire         valid_out, // avalon_streaming_source.valid
		output wire [127:0] data_out,  //                        .data
		input  wire         ready_out, //                        .ready
		input  wire [6:0]   address,   //            avalon_slave.address
		input  wire         read,      //                        .read
		input  wire         write,     //                        .write
		input  wire [31:0]  writedata, //                        .writedata
		output wire [31:0]  readdata   //                        .readdata
	);
endmodule

