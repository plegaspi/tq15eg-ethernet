/////////////////////////////////////////////////////////////////////////////////
// Two-port wrapper: instantiate two independent RGMII UDP/ARP loopback cores.
/////////////////////////////////////////////////////////////////////////////////

module eth_udp_loopback_rgmii_2p(
  // port0 (kept compatible with existing single-port constraints)
  input         rgmii_rx_clk_i,
  input  [3:0]  rgmii_rxd,
  input         rgmii_rxdv,
  output        rgmii_tx_clk,
  output  [3:0] rgmii_txd,
  output        rgmii_txen,
  output        eth_mdc,
  output        eth_mdio,
  output  [7:0] led,

  // port1 (new)
  input         rgmii1_rx_clk_i,
  input  [3:0]  rgmii1_rxd,
  input         rgmii1_rxdv,
  output        rgmii1_tx_clk,
  output  [3:0] rgmii1_txd,
  output        rgmii1_txen,
  output        eth1_mdc,
  output        eth1_mdio
);

parameter LOCAL_MAC0  = 48'h00_0a_35_01_fe_c0;
parameter LOCAL_IP0   = 32'hc0_a8_00_02;
parameter LOCAL_PORT0 = 16'd5000;
parameter RGMII_TX_CLK_SHIFT_EN0 = 1'b1;

parameter LOCAL_MAC1  = 48'h00_0a_35_01_fe_c1;
parameter LOCAL_IP1   = 32'hc0_a8_00_03;
parameter LOCAL_PORT1 = 16'd5001;
parameter RGMII_TX_CLK_SHIFT_EN1 = 1'b0;

wire [7:0] led1_unused;

  eth_udp_loopback_rgmii #(
    .LOCAL_MAC(LOCAL_MAC0),
    .LOCAL_IP(LOCAL_IP0),
    .LOCAL_PORT(LOCAL_PORT0),
    .RGMII_TX_CLK_SHIFT_EN(RGMII_TX_CLK_SHIFT_EN0)
  ) u_port0 (
    .rgmii_rx_clk_i(rgmii_rx_clk_i),
    .rgmii_rxd(rgmii_rxd),
    .rgmii_rxdv(rgmii_rxdv),
    .rgmii_tx_clk(rgmii_tx_clk),
    .rgmii_txd(rgmii_txd),
    .rgmii_txen(rgmii_txen),
    .eth_mdc(eth_mdc),
    .eth_mdio(eth_mdio),
    .led(led)
  );

  eth_udp_loopback_rgmii #(
    .LOCAL_MAC(LOCAL_MAC1),
    .LOCAL_IP(LOCAL_IP1),
    .LOCAL_PORT(LOCAL_PORT1),
    .RGMII_TX_CLK_SHIFT_EN(RGMII_TX_CLK_SHIFT_EN1)
  ) u_port1 (
    .rgmii_rx_clk_i(rgmii1_rx_clk_i),
    .rgmii_rxd(rgmii1_rxd),
    .rgmii_rxdv(rgmii1_rxdv),
    .rgmii_tx_clk(rgmii1_tx_clk),
    .rgmii_txd(rgmii1_txd),
    .rgmii_txen(rgmii1_txen),
    .eth_mdc(eth1_mdc),
    .eth_mdio(eth1_mdio),
    .led(led1_unused)
  );

endmodule

