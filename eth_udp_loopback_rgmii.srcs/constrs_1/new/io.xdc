#==============================================================================
# io.xdc - Zynq UltraScale+ MPSoC (TQ15EG) - single-port baseline (ETH0 only)
#==============================================================================

set_property BITSTREAM.CONFIG.UNUSEDPIN Pullnone [current_design]

#==============================================================================
# LED - Bank 26 (LVCMOS33)
#==============================================================================
set_property PACKAGE_PIN F16 [get_ports {led[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[0]}]
set_property PACKAGE_PIN F15 [get_ports {led[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[1]}]
set_property PACKAGE_PIN D16 [get_ports {led[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[2]}]
set_property PACKAGE_PIN C16 [get_ports {led[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[3]}]
set_property PACKAGE_PIN B16 [get_ports {led[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[4]}]
set_property PACKAGE_PIN A16 [get_ports {led[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[5]}]
set_property PACKAGE_PIN B15 [get_ports {led[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[6]}]
set_property PACKAGE_PIN A15 [get_ports {led[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[7]}]

#==============================================================================
# ETH0 RGMII - Package pins
#==============================================================================
set_property PACKAGE_PIN G14 [get_ports {rgmii_rxd[3]}]
set_property PACKAGE_PIN D11 [get_ports {rgmii_rxd[2]}]
set_property PACKAGE_PIN D10 [get_ports {rgmii_rxd[1]}]
set_property PACKAGE_PIN J16 [get_ports {rgmii_rxd[0]}]
set_property PACKAGE_PIN J15 [get_ports rgmii_rxdv]
set_property PACKAGE_PIN J12 [get_ports rgmii_rx_clk_i]
set_property PACKAGE_PIN F10 [get_ports {rgmii_txd[3]}]
set_property PACKAGE_PIN E10 [get_ports {rgmii_txd[2]}]
set_property PACKAGE_PIN H10 [get_ports {rgmii_txd[1]}]
set_property PACKAGE_PIN G10 [get_ports {rgmii_txd[0]}]
set_property PACKAGE_PIN H12 [get_ports rgmii_txen]
set_property PACKAGE_PIN J11 [get_ports rgmii_tx_clk]
set_property PACKAGE_PIN G15 [get_ports eth_mdc]
set_property PACKAGE_PIN F11 [get_ports eth_mdio]

#==============================================================================
# ETH0 RGMII - IO standards / drive
#==============================================================================
set_property IOSTANDARD LVCMOS18 [get_ports {rgmii_rxd[3]}]
set_property IOSTANDARD LVCMOS18 [get_ports {rgmii_rxd[2]}]
set_property IOSTANDARD LVCMOS18 [get_ports {rgmii_rxd[1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {rgmii_rxd[0]}]
set_property IOSTANDARD LVCMOS18 [get_ports rgmii_rxdv]
set_property IOSTANDARD LVCMOS18 [get_ports rgmii_rx_clk_i]
set_property IOSTANDARD LVCMOS18 [get_ports {rgmii_txd[3]}]
set_property IOSTANDARD LVCMOS18 [get_ports {rgmii_txd[2]}]
set_property IOSTANDARD LVCMOS18 [get_ports {rgmii_txd[1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {rgmii_txd[0]}]
set_property IOSTANDARD LVCMOS18 [get_ports rgmii_txen]
set_property IOSTANDARD LVCMOS18 [get_ports rgmii_tx_clk]
set_property IOSTANDARD LVCMOS18 [get_ports eth_mdc]
set_property IOSTANDARD LVCMOS18 [get_ports eth_mdio]
set_property SLEW FAST [get_ports {rgmii_txd[*]}]
set_property SLEW FAST [get_ports rgmii_txen]
set_property SLEW FAST [get_ports rgmii_tx_clk]
set_property DRIVE 8 [get_ports {rgmii_txd[*]}]
set_property DRIVE 8 [get_ports rgmii_txen]
set_property DRIVE 8 [get_ports rgmii_tx_clk]

# External RX clock from PHY
create_clock -period 8.000 -name rgmii0_rx_clk [get_ports rgmii_rx_clk_i]

#==============================================================================
# UltraScale+ HD-bank clock routing demotions (single-port net names)
#==============================================================================
set_property CLOCK_DEDICATED_ROUTE ANY_CMT_COLUMN [get_nets rgmii_rx_clk_i_IBUF_inst/O]
set_property CLOCK_DEDICATED_ROUTE BACKBONE [get_nets rgmii_rx_clk_buf]

#==============================================================================
# DRC waivers - ILA BRAM false-positive CLOCK_DOMAINS check
#==============================================================================
create_waiver -type DRC -id {AVAL-244} -user "neutrino" -desc "ILA trace memory uses INDEPENDENT as conservative default" -timestamp "Wed Feb 25 01:28:32 GMT 2026"
create_waiver -type DRC -id {AVAL-245} -user "neutrino" -desc "ILA trace memory uses INDEPENDENT as conservative default" -timestamp "Wed Feb 25 01:28:32 GMT 2026"


create_debug_core u_ila_0 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_0]
set_property ALL_PROBE_SAME_MU_CNT 1 [get_debug_cores u_ila_0]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_0]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_0]
set_property C_EN_STRG_QUAL false [get_debug_cores u_ila_0]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_0]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_0]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_0]
set_property port_width 1 [get_debug_ports u_ila_0/clk]
connect_debug_port u_ila_0/clk [get_nets [list eth_udp_rx_gmii/clk125m_o]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe0]
set_property port_width 5 [get_debug_ports u_ila_0/probe0]
connect_debug_port u_ila_0/probe0 [get_nets [list {eth_msg_dat_cnt[0]} {eth_msg_dat_cnt[1]} {eth_msg_dat_cnt[2]} {eth_msg_dat_cnt[3]} {eth_msg_dat_cnt[4]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe1]
set_property port_width 16 [get_debug_ports u_ila_0/probe1]
connect_debug_port u_ila_0/probe1 [get_nets [list {rx_data_length[0]} {rx_data_length[1]} {rx_data_length[2]} {rx_data_length[3]} {rx_data_length[4]} {rx_data_length[5]} {rx_data_length[6]} {rx_data_length[7]} {rx_data_length[8]} {rx_data_length[9]} {rx_data_length[10]} {rx_data_length[11]} {rx_data_length[12]} {rx_data_length[13]} {rx_data_length[14]} {rx_data_length[15]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe2]
set_property port_width 16 [get_debug_ports u_ila_0/probe2]
connect_debug_port u_ila_0/probe2 [get_nets [list {tx_data_length[0]} {tx_data_length[1]} {tx_data_length[2]} {tx_data_length[3]} {tx_data_length[4]} {tx_data_length[5]} {tx_data_length[6]} {tx_data_length[7]} {tx_data_length[8]} {tx_data_length[9]} {tx_data_length[10]} {tx_data_length[11]} {tx_data_length[12]} {tx_data_length[13]} {tx_data_length[14]} {tx_data_length[15]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe3]
set_property port_width 8 [get_debug_ports u_ila_0/probe3]
connect_debug_port u_ila_0/probe3 [get_nets [list {gmii_txd[0]} {gmii_txd[1]} {gmii_txd[2]} {gmii_txd[3]} {gmii_txd[4]} {gmii_txd[5]} {gmii_txd[6]} {gmii_txd[7]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe4]
set_property port_width 1 [get_debug_ports u_ila_0/probe4]
connect_debug_port u_ila_0/probe4 [get_nets [list arp_tx_done]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe5]
set_property port_width 1 [get_debug_ports u_ila_0/probe5]
connect_debug_port u_ila_0/probe5 [get_nets [list arp_tx_en_pulse]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe6]
set_property port_width 1 [get_debug_ports u_ila_0/probe6]
connect_debug_port u_ila_0/probe6 [get_nets [list arp_tx_state]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe7]
set_property port_width 1 [get_debug_ports u_ila_0/probe7]
connect_debug_port u_ila_0/probe7 [get_nets [list eth_msg_rd_en]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe8]
set_property port_width 1 [get_debug_ports u_ila_0/probe8]
connect_debug_port u_ila_0/probe8 [get_nets [list eth_msg_wr_en]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe9]
set_property port_width 1 [get_debug_ports u_ila_0/probe9]
connect_debug_port u_ila_0/probe9 [get_nets [list eth_tx_state]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe10]
set_property port_width 1 [get_debug_ports u_ila_0/probe10]
connect_debug_port u_ila_0/probe10 [get_nets [list gmii_txen]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe11]
set_property port_width 1 [get_debug_ports u_ila_0/probe11]
connect_debug_port u_ila_0/probe11 [get_nets [list rx_payload_valid]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe12]
set_property port_width 1 [get_debug_ports u_ila_0/probe12]
connect_debug_port u_ila_0/probe12 [get_nets [list rx_pkt_done]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe13]
set_property port_width 1 [get_debug_ports u_ila_0/probe13]
connect_debug_port u_ila_0/probe13 [get_nets [list rx_pkt_err]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe14]
set_property port_width 1 [get_debug_ports u_ila_0/probe14]
connect_debug_port u_ila_0/probe14 [get_nets [list tx_done]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe15]
set_property port_width 1 [get_debug_ports u_ila_0/probe15]
connect_debug_port u_ila_0/probe15 [get_nets [list tx_en_pulse]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe16]
set_property port_width 1 [get_debug_ports u_ila_0/probe16]
connect_debug_port u_ila_0/probe16 [get_nets [list tx_payload_req]]
set_property C_CLK_INPUT_FREQ_HZ 300000000 [get_debug_cores dbg_hub]
set_property C_ENABLE_CLK_DIVIDER false [get_debug_cores dbg_hub]
set_property C_USER_SCAN_CHAIN 1 [get_debug_cores dbg_hub]
connect_debug_port dbg_hub/clk [get_nets clk125m]
