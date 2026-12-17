	aes_xts u0 (
		.clk       (_connected_to_clk_),       //   input,    width = 1,                   clock.clk
		.rst_n     (_connected_to_rst_n_),     //   input,    width = 1,              reset_sink.reset_n
		.valid_in  (_connected_to_valid_in_),  //   input,    width = 1,   avalon_streaming_sink.valid
		.data_in   (_connected_to_data_in_),   //   input,  width = 128,                        .data
		.ready_in  (_connected_to_ready_in_),  //  output,    width = 1,                        .ready
		.valid_out (_connected_to_valid_out_), //  output,    width = 1, avalon_streaming_source.valid
		.data_out  (_connected_to_data_out_),  //  output,  width = 128,                        .data
		.ready_out (_connected_to_ready_out_), //   input,    width = 1,                        .ready
		.address   (_connected_to_address_),   //   input,    width = 7,            avalon_slave.address
		.read      (_connected_to_read_),      //   input,    width = 1,                        .read
		.write     (_connected_to_write_),     //   input,    width = 1,                        .write
		.writedata (_connected_to_writedata_), //   input,   width = 32,                        .writedata
		.readdata  (_connected_to_readdata_)   //  output,   width = 32,                        .readdata
	);

