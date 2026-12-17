	lz4 u0 (
		.clk               (_connected_to_clk_),               //   input,   width = 1,                   clock.clk
		.avs_address       (_connected_to_avs_address_),       //   input,   width = 4,          avalon_slave_0.address
		.avs_read          (_connected_to_avs_read_),          //   input,   width = 1,                        .read
		.avs_write         (_connected_to_avs_write_),         //   input,   width = 1,                        .write
		.avs_writedata     (_connected_to_avs_writedata_),     //   input,  width = 32,                        .writedata
		.avs_byteenable    (_connected_to_avs_byteenable_),    //   input,   width = 4,                        .byteenable
		.avs_readdata      (_connected_to_avs_readdata_),      //  output,  width = 32,                        .readdata
		.avs_waitrequest   (_connected_to_avs_waitrequest_),   //  output,   width = 1,                        .waitrequest
		.rst_n             (_connected_to_rst_n_),             //   input,   width = 1,              reset_sink.reset_n
		.asi_data          (_connected_to_asi_data_),          //   input,  width = 32,   avalon_streaming_sink.data
		.asi_valid         (_connected_to_asi_valid_),         //   input,   width = 1,                        .valid
		.asi_ready         (_connected_to_asi_ready_),         //  output,   width = 1,                        .ready
		.aso_empty         (_connected_to_aso_empty_),         //  output,   width = 2, avalon_streaming_source.empty
		.aso_data          (_connected_to_aso_data_),          //  output,  width = 32,                        .data
		.aso_valid         (_connected_to_aso_valid_),         //  output,   width = 1,                        .valid
		.aso_ready         (_connected_to_aso_ready_),         //   input,   width = 1,                        .ready
		.aso_startofpacket (_connected_to_aso_startofpacket_), //  output,   width = 1,                        .startofpacket
		.aso_endofpacket   (_connected_to_aso_endofpacket_),   //  output,   width = 1,                        .endofpacket
		.irq               (_connected_to_irq_)                //  output,   width = 1,        interrupt_sender.irq
	);

