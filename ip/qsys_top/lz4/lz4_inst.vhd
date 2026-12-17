	component lz4 is
		port (
			clk               : in  std_logic                     := 'X';             -- clk
			avs_address       : in  std_logic_vector(3 downto 0)  := (others => 'X'); -- address
			avs_read          : in  std_logic                     := 'X';             -- read
			avs_write         : in  std_logic                     := 'X';             -- write
			avs_writedata     : in  std_logic_vector(31 downto 0) := (others => 'X'); -- writedata
			avs_byteenable    : in  std_logic_vector(3 downto 0)  := (others => 'X'); -- byteenable
			avs_readdata      : out std_logic_vector(31 downto 0);                    -- readdata
			avs_waitrequest   : out std_logic;                                        -- waitrequest
			rst_n             : in  std_logic                     := 'X';             -- reset_n
			asi_data          : in  std_logic_vector(31 downto 0) := (others => 'X'); -- data
			asi_valid         : in  std_logic                     := 'X';             -- valid
			asi_ready         : out std_logic;                                        -- ready
			aso_empty         : out std_logic_vector(1 downto 0);                     -- empty
			aso_data          : out std_logic_vector(31 downto 0);                    -- data
			aso_valid         : out std_logic;                                        -- valid
			aso_ready         : in  std_logic                     := 'X';             -- ready
			aso_startofpacket : out std_logic;                                        -- startofpacket
			aso_endofpacket   : out std_logic;                                        -- endofpacket
			irq               : out std_logic                                         -- irq
		);
	end component lz4;

	u0 : component lz4
		port map (
			clk               => CONNECTED_TO_clk,               --                   clock.clk
			avs_address       => CONNECTED_TO_avs_address,       --          avalon_slave_0.address
			avs_read          => CONNECTED_TO_avs_read,          --                        .read
			avs_write         => CONNECTED_TO_avs_write,         --                        .write
			avs_writedata     => CONNECTED_TO_avs_writedata,     --                        .writedata
			avs_byteenable    => CONNECTED_TO_avs_byteenable,    --                        .byteenable
			avs_readdata      => CONNECTED_TO_avs_readdata,      --                        .readdata
			avs_waitrequest   => CONNECTED_TO_avs_waitrequest,   --                        .waitrequest
			rst_n             => CONNECTED_TO_rst_n,             --              reset_sink.reset_n
			asi_data          => CONNECTED_TO_asi_data,          --   avalon_streaming_sink.data
			asi_valid         => CONNECTED_TO_asi_valid,         --                        .valid
			asi_ready         => CONNECTED_TO_asi_ready,         --                        .ready
			aso_empty         => CONNECTED_TO_aso_empty,         -- avalon_streaming_source.empty
			aso_data          => CONNECTED_TO_aso_data,          --                        .data
			aso_valid         => CONNECTED_TO_aso_valid,         --                        .valid
			aso_ready         => CONNECTED_TO_aso_ready,         --                        .ready
			aso_startofpacket => CONNECTED_TO_aso_startofpacket, --                        .startofpacket
			aso_endofpacket   => CONNECTED_TO_aso_endofpacket,   --                        .endofpacket
			irq               => CONNECTED_TO_irq                --        interrupt_sender.irq
		);

