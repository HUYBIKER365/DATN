	component qsys_top is
		port (
			clk_100_clk                           : in    std_logic                     := 'X';             -- clk
			reset_reset_n                         : in    std_logic                     := 'X';             -- reset_n
			ninit_done_ninit_done                 : out   std_logic;                                        -- ninit_done
			h2f_reset_reset                       : out   std_logic;                                        -- reset
			h2f_warm_reset_handshake_reset_req    : out   std_logic;                                        -- reset_req
			h2f_warm_reset_handshake_reset_ack    : in    std_logic                     := 'X';             -- reset_ack
			hps_io_hps_osc_clk                    : in    std_logic                     := 'X';             -- hps_osc_clk
			hps_io_sdmmc_data0                    : inout std_logic                     := 'X';             -- sdmmc_data0
			hps_io_sdmmc_data1                    : inout std_logic                     := 'X';             -- sdmmc_data1
			hps_io_sdmmc_cclk                     : out   std_logic;                                        -- sdmmc_cclk
			hps_io_sdmmc_data2                    : inout std_logic                     := 'X';             -- sdmmc_data2
			hps_io_sdmmc_data3                    : inout std_logic                     := 'X';             -- sdmmc_data3
			hps_io_sdmmc_cmd                      : inout std_logic                     := 'X';             -- sdmmc_cmd
			hps_io_usb0_clk                       : in    std_logic                     := 'X';             -- usb0_clk
			hps_io_usb0_stp                       : out   std_logic;                                        -- usb0_stp
			hps_io_usb0_dir                       : in    std_logic                     := 'X';             -- usb0_dir
			hps_io_usb0_data0                     : inout std_logic                     := 'X';             -- usb0_data0
			hps_io_usb0_data1                     : inout std_logic                     := 'X';             -- usb0_data1
			hps_io_usb0_nxt                       : in    std_logic                     := 'X';             -- usb0_nxt
			hps_io_usb0_data2                     : inout std_logic                     := 'X';             -- usb0_data2
			hps_io_usb0_data3                     : inout std_logic                     := 'X';             -- usb0_data3
			hps_io_usb0_data4                     : inout std_logic                     := 'X';             -- usb0_data4
			hps_io_usb0_data5                     : inout std_logic                     := 'X';             -- usb0_data5
			hps_io_usb0_data6                     : inout std_logic                     := 'X';             -- usb0_data6
			hps_io_usb0_data7                     : inout std_logic                     := 'X';             -- usb0_data7
			hps_io_emac0_tx_clk                   : out   std_logic;                                        -- emac0_tx_clk
			hps_io_emac0_tx_ctl                   : out   std_logic;                                        -- emac0_tx_ctl
			hps_io_emac0_rx_clk                   : in    std_logic                     := 'X';             -- emac0_rx_clk
			hps_io_emac0_rx_ctl                   : in    std_logic                     := 'X';             -- emac0_rx_ctl
			hps_io_emac0_txd0                     : out   std_logic;                                        -- emac0_txd0
			hps_io_emac0_txd1                     : out   std_logic;                                        -- emac0_txd1
			hps_io_emac0_rxd0                     : in    std_logic                     := 'X';             -- emac0_rxd0
			hps_io_emac0_rxd1                     : in    std_logic                     := 'X';             -- emac0_rxd1
			hps_io_emac0_txd2                     : out   std_logic;                                        -- emac0_txd2
			hps_io_emac0_txd3                     : out   std_logic;                                        -- emac0_txd3
			hps_io_emac0_rxd2                     : in    std_logic                     := 'X';             -- emac0_rxd2
			hps_io_emac0_rxd3                     : in    std_logic                     := 'X';             -- emac0_rxd3
			hps_io_mdio0_mdio                     : inout std_logic                     := 'X';             -- mdio0_mdio
			hps_io_mdio0_mdc                      : out   std_logic;                                        -- mdio0_mdc
			hps_io_uart1_tx                       : out   std_logic;                                        -- uart1_tx
			hps_io_uart1_rx                       : in    std_logic                     := 'X';             -- uart1_rx
			hps_io_i2c1_sda                       : inout std_logic                     := 'X';             -- i2c1_sda
			hps_io_i2c1_scl                       : inout std_logic                     := 'X';             -- i2c1_scl
			hps_io_gpio28                         : inout std_logic                     := 'X';             -- gpio28
			hps_io_gpio34                         : inout std_logic                     := 'X';             -- gpio34
			hps_io_gpio40                         : inout std_logic                     := 'X';             -- gpio40
			hps_io_gpio41                         : inout std_logic                     := 'X';             -- gpio41
			f2h_irq1_in_irq                       : in    std_logic_vector(31 downto 0) := (others => 'X'); -- irq
			emif_hps_emif_mem_0_mem_cs            : out   std_logic_vector(0 downto 0);                     -- mem_cs
			emif_hps_emif_mem_0_mem_ca            : out   std_logic_vector(5 downto 0);                     -- mem_ca
			emif_hps_emif_mem_0_mem_cke           : out   std_logic_vector(0 downto 0);                     -- mem_cke
			emif_hps_emif_mem_0_mem_dq            : inout std_logic_vector(31 downto 0) := (others => 'X'); -- mem_dq
			emif_hps_emif_mem_0_mem_dqs_t         : inout std_logic_vector(3 downto 0)  := (others => 'X'); -- mem_dqs_t
			emif_hps_emif_mem_0_mem_dqs_c         : inout std_logic_vector(3 downto 0)  := (others => 'X'); -- mem_dqs_c
			emif_hps_emif_mem_0_mem_dmi           : inout std_logic_vector(3 downto 0)  := (others => 'X'); -- mem_dmi
			emif_hps_emif_mem_ck_0_mem_ck_t       : out   std_logic_vector(0 downto 0);                     -- mem_ck_t
			emif_hps_emif_mem_ck_0_mem_ck_c       : out   std_logic_vector(0 downto 0);                     -- mem_ck_c
			emif_hps_emif_mem_reset_n_mem_reset_n : out   std_logic;                                        -- mem_reset_n
			emif_hps_emif_oct_0_oct_rzqin         : in    std_logic                     := 'X';             -- oct_rzqin
			emif_hps_emif_ref_clk_0_clk           : in    std_logic                     := 'X';             -- clk
			button_pio_external_connection_export : in    std_logic_vector(3 downto 0)  := (others => 'X'); -- export
			dipsw_pio_external_connection_export  : in    std_logic_vector(3 downto 0)  := (others => 'X'); -- export
			led_pio_external_connection_in_port   : in    std_logic_vector(2 downto 0)  := (others => 'X'); -- in_port
			led_pio_external_connection_out_port  : out   std_logic_vector(2 downto 0)                      -- out_port
		);
	end component qsys_top;

	u0 : component qsys_top
		port map (
			clk_100_clk                           => CONNECTED_TO_clk_100_clk,                           --                        clk_100.clk
			reset_reset_n                         => CONNECTED_TO_reset_reset_n,                         --                          reset.reset_n
			ninit_done_ninit_done                 => CONNECTED_TO_ninit_done_ninit_done,                 --                     ninit_done.ninit_done
			h2f_reset_reset                       => CONNECTED_TO_h2f_reset_reset,                       --                      h2f_reset.reset
			h2f_warm_reset_handshake_reset_req    => CONNECTED_TO_h2f_warm_reset_handshake_reset_req,    --       h2f_warm_reset_handshake.reset_req
			h2f_warm_reset_handshake_reset_ack    => CONNECTED_TO_h2f_warm_reset_handshake_reset_ack,    --                               .reset_ack
			hps_io_hps_osc_clk                    => CONNECTED_TO_hps_io_hps_osc_clk,                    --                         hps_io.hps_osc_clk
			hps_io_sdmmc_data0                    => CONNECTED_TO_hps_io_sdmmc_data0,                    --                               .sdmmc_data0
			hps_io_sdmmc_data1                    => CONNECTED_TO_hps_io_sdmmc_data1,                    --                               .sdmmc_data1
			hps_io_sdmmc_cclk                     => CONNECTED_TO_hps_io_sdmmc_cclk,                     --                               .sdmmc_cclk
			hps_io_sdmmc_data2                    => CONNECTED_TO_hps_io_sdmmc_data2,                    --                               .sdmmc_data2
			hps_io_sdmmc_data3                    => CONNECTED_TO_hps_io_sdmmc_data3,                    --                               .sdmmc_data3
			hps_io_sdmmc_cmd                      => CONNECTED_TO_hps_io_sdmmc_cmd,                      --                               .sdmmc_cmd
			hps_io_usb0_clk                       => CONNECTED_TO_hps_io_usb0_clk,                       --                               .usb0_clk
			hps_io_usb0_stp                       => CONNECTED_TO_hps_io_usb0_stp,                       --                               .usb0_stp
			hps_io_usb0_dir                       => CONNECTED_TO_hps_io_usb0_dir,                       --                               .usb0_dir
			hps_io_usb0_data0                     => CONNECTED_TO_hps_io_usb0_data0,                     --                               .usb0_data0
			hps_io_usb0_data1                     => CONNECTED_TO_hps_io_usb0_data1,                     --                               .usb0_data1
			hps_io_usb0_nxt                       => CONNECTED_TO_hps_io_usb0_nxt,                       --                               .usb0_nxt
			hps_io_usb0_data2                     => CONNECTED_TO_hps_io_usb0_data2,                     --                               .usb0_data2
			hps_io_usb0_data3                     => CONNECTED_TO_hps_io_usb0_data3,                     --                               .usb0_data3
			hps_io_usb0_data4                     => CONNECTED_TO_hps_io_usb0_data4,                     --                               .usb0_data4
			hps_io_usb0_data5                     => CONNECTED_TO_hps_io_usb0_data5,                     --                               .usb0_data5
			hps_io_usb0_data6                     => CONNECTED_TO_hps_io_usb0_data6,                     --                               .usb0_data6
			hps_io_usb0_data7                     => CONNECTED_TO_hps_io_usb0_data7,                     --                               .usb0_data7
			hps_io_emac0_tx_clk                   => CONNECTED_TO_hps_io_emac0_tx_clk,                   --                               .emac0_tx_clk
			hps_io_emac0_tx_ctl                   => CONNECTED_TO_hps_io_emac0_tx_ctl,                   --                               .emac0_tx_ctl
			hps_io_emac0_rx_clk                   => CONNECTED_TO_hps_io_emac0_rx_clk,                   --                               .emac0_rx_clk
			hps_io_emac0_rx_ctl                   => CONNECTED_TO_hps_io_emac0_rx_ctl,                   --                               .emac0_rx_ctl
			hps_io_emac0_txd0                     => CONNECTED_TO_hps_io_emac0_txd0,                     --                               .emac0_txd0
			hps_io_emac0_txd1                     => CONNECTED_TO_hps_io_emac0_txd1,                     --                               .emac0_txd1
			hps_io_emac0_rxd0                     => CONNECTED_TO_hps_io_emac0_rxd0,                     --                               .emac0_rxd0
			hps_io_emac0_rxd1                     => CONNECTED_TO_hps_io_emac0_rxd1,                     --                               .emac0_rxd1
			hps_io_emac0_txd2                     => CONNECTED_TO_hps_io_emac0_txd2,                     --                               .emac0_txd2
			hps_io_emac0_txd3                     => CONNECTED_TO_hps_io_emac0_txd3,                     --                               .emac0_txd3
			hps_io_emac0_rxd2                     => CONNECTED_TO_hps_io_emac0_rxd2,                     --                               .emac0_rxd2
			hps_io_emac0_rxd3                     => CONNECTED_TO_hps_io_emac0_rxd3,                     --                               .emac0_rxd3
			hps_io_mdio0_mdio                     => CONNECTED_TO_hps_io_mdio0_mdio,                     --                               .mdio0_mdio
			hps_io_mdio0_mdc                      => CONNECTED_TO_hps_io_mdio0_mdc,                      --                               .mdio0_mdc
			hps_io_uart1_tx                       => CONNECTED_TO_hps_io_uart1_tx,                       --                               .uart1_tx
			hps_io_uart1_rx                       => CONNECTED_TO_hps_io_uart1_rx,                       --                               .uart1_rx
			hps_io_i2c1_sda                       => CONNECTED_TO_hps_io_i2c1_sda,                       --                               .i2c1_sda
			hps_io_i2c1_scl                       => CONNECTED_TO_hps_io_i2c1_scl,                       --                               .i2c1_scl
			hps_io_gpio28                         => CONNECTED_TO_hps_io_gpio28,                         --                               .gpio28
			hps_io_gpio34                         => CONNECTED_TO_hps_io_gpio34,                         --                               .gpio34
			hps_io_gpio40                         => CONNECTED_TO_hps_io_gpio40,                         --                               .gpio40
			hps_io_gpio41                         => CONNECTED_TO_hps_io_gpio41,                         --                               .gpio41
			f2h_irq1_in_irq                       => CONNECTED_TO_f2h_irq1_in_irq,                       --                    f2h_irq1_in.irq
			emif_hps_emif_mem_0_mem_cs            => CONNECTED_TO_emif_hps_emif_mem_0_mem_cs,            --            emif_hps_emif_mem_0.mem_cs
			emif_hps_emif_mem_0_mem_ca            => CONNECTED_TO_emif_hps_emif_mem_0_mem_ca,            --                               .mem_ca
			emif_hps_emif_mem_0_mem_cke           => CONNECTED_TO_emif_hps_emif_mem_0_mem_cke,           --                               .mem_cke
			emif_hps_emif_mem_0_mem_dq            => CONNECTED_TO_emif_hps_emif_mem_0_mem_dq,            --                               .mem_dq
			emif_hps_emif_mem_0_mem_dqs_t         => CONNECTED_TO_emif_hps_emif_mem_0_mem_dqs_t,         --                               .mem_dqs_t
			emif_hps_emif_mem_0_mem_dqs_c         => CONNECTED_TO_emif_hps_emif_mem_0_mem_dqs_c,         --                               .mem_dqs_c
			emif_hps_emif_mem_0_mem_dmi           => CONNECTED_TO_emif_hps_emif_mem_0_mem_dmi,           --                               .mem_dmi
			emif_hps_emif_mem_ck_0_mem_ck_t       => CONNECTED_TO_emif_hps_emif_mem_ck_0_mem_ck_t,       --         emif_hps_emif_mem_ck_0.mem_ck_t
			emif_hps_emif_mem_ck_0_mem_ck_c       => CONNECTED_TO_emif_hps_emif_mem_ck_0_mem_ck_c,       --                               .mem_ck_c
			emif_hps_emif_mem_reset_n_mem_reset_n => CONNECTED_TO_emif_hps_emif_mem_reset_n_mem_reset_n, --      emif_hps_emif_mem_reset_n.mem_reset_n
			emif_hps_emif_oct_0_oct_rzqin         => CONNECTED_TO_emif_hps_emif_oct_0_oct_rzqin,         --            emif_hps_emif_oct_0.oct_rzqin
			emif_hps_emif_ref_clk_0_clk           => CONNECTED_TO_emif_hps_emif_ref_clk_0_clk,           --        emif_hps_emif_ref_clk_0.clk
			button_pio_external_connection_export => CONNECTED_TO_button_pio_external_connection_export, -- button_pio_external_connection.export
			dipsw_pio_external_connection_export  => CONNECTED_TO_dipsw_pio_external_connection_export,  --  dipsw_pio_external_connection.export
			led_pio_external_connection_in_port   => CONNECTED_TO_led_pio_external_connection_in_port,   --    led_pio_external_connection.in_port
			led_pio_external_connection_out_port  => CONNECTED_TO_led_pio_external_connection_out_port   --                               .out_port
		);

