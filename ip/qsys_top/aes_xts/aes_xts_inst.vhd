	component aes_xts is
		port (
			clk       : in  std_logic                      := 'X';             -- clk
			rst_n     : in  std_logic                      := 'X';             -- reset_n
			valid_in  : in  std_logic                      := 'X';             -- valid
			data_in   : in  std_logic_vector(127 downto 0) := (others => 'X'); -- data
			ready_in  : out std_logic;                                         -- ready
			valid_out : out std_logic;                                         -- valid
			data_out  : out std_logic_vector(127 downto 0);                    -- data
			ready_out : in  std_logic                      := 'X';             -- ready
			address   : in  std_logic_vector(6 downto 0)   := (others => 'X'); -- address
			read      : in  std_logic                      := 'X';             -- read
			write     : in  std_logic                      := 'X';             -- write
			writedata : in  std_logic_vector(31 downto 0)  := (others => 'X'); -- writedata
			readdata  : out std_logic_vector(31 downto 0)                      -- readdata
		);
	end component aes_xts;

	u0 : component aes_xts
		port map (
			clk       => CONNECTED_TO_clk,       --                   clock.clk
			rst_n     => CONNECTED_TO_rst_n,     --              reset_sink.reset_n
			valid_in  => CONNECTED_TO_valid_in,  --   avalon_streaming_sink.valid
			data_in   => CONNECTED_TO_data_in,   --                        .data
			ready_in  => CONNECTED_TO_ready_in,  --                        .ready
			valid_out => CONNECTED_TO_valid_out, -- avalon_streaming_source.valid
			data_out  => CONNECTED_TO_data_out,  --                        .data
			ready_out => CONNECTED_TO_ready_out, --                        .ready
			address   => CONNECTED_TO_address,   --            avalon_slave.address
			read      => CONNECTED_TO_read,      --                        .read
			write     => CONNECTED_TO_write,     --                        .write
			writedata => CONNECTED_TO_writedata, --                        .writedata
			readdata  => CONNECTED_TO_readdata   --                        .readdata
		);

