/////////////////////////////////////////////////////////////////////////////////
// ARP RX module, GMII interface
/////////////////////////////////////////////////////////////////////////////////

module eth_arp_rx_gmii(
  input         reset_p,
  input  [47:0] local_mac,
  input  [31:0] local_ip,

  input         clk125m,
  input         gmii_rxdv,
  input  [7:0]  gmii_rxd,

  output reg         arp_req_valid,
  output reg [47:0]  arp_req_sender_mac,
  output reg [31:0]  arp_req_sender_ip
);

  localparam [2:0]
    IDLE        = 3'b001,
    RX_PREAMBLE = 3'b010,
    RX_ETH      = 3'b011,
    RX_ARP      = 3'b100,
    RX_CHECK    = 3'b101,
    RX_WAIT_END = 3'b110;

  reg [2:0] curr_state;
  reg [2:0] next_state;

  reg [7:0] rx_data_dly1;
  reg [7:0] rx_data_dly2;
  reg       rx_dv_dly1;
  reg       rx_dv_dly2;

  reg [3:0] cnt_preamble;
  reg [3:0] cnt_eth;
  reg [4:0] cnt_arp;

  reg [47:0] rx_dst_mac;
  reg [47:0] rx_src_mac;
  reg [15:0] rx_eth_type;

  reg [15:0] arp_htype;
  reg [15:0] arp_ptype;
  reg [7:0]  arp_hlen;
  reg [7:0]  arp_plen;
  reg [15:0] arp_oper;
  reg [47:0] arp_sha;
  reg [31:0] arp_spa;
  reg [47:0] arp_tha;
  reg [31:0] arp_tpa;

  wire eth_is_arp;
  wire eth_for_local_or_bcast;
  wire arp_req_match;

  assign eth_is_arp = ({rx_eth_type[15:8], rx_data_dly2} == 16'h0806);
  assign eth_for_local_or_bcast = (rx_dst_mac == local_mac) || (rx_dst_mac == 48'hFF_FF_FF_FF_FF_FF);
  assign arp_req_match = (arp_htype == 16'h0001) &&
                         (arp_ptype == 16'h0800) &&
                         (arp_hlen  == 8'd6) &&
                         (arp_plen  == 8'd4) &&
                         (arp_oper  == 16'h0001) &&
                         (arp_tpa   == local_ip);

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
    begin
      rx_data_dly1 <= 8'd0;
      rx_data_dly2 <= 8'd0;
      rx_dv_dly1   <= 1'b0;
      rx_dv_dly2   <= 1'b0;
    end
    else
    begin
      rx_data_dly1 <= gmii_rxd;
      rx_data_dly2 <= rx_data_dly1;
      rx_dv_dly1   <= gmii_rxdv;
      rx_dv_dly2   <= rx_dv_dly1;
    end
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      curr_state <= IDLE;
    else
      curr_state <= next_state;
  end

  always@(*)
  begin
    case(curr_state)
      IDLE:
      begin
        if((rx_dv_dly1 == 1'b1) && (rx_dv_dly2 == 1'b0))
          next_state = RX_PREAMBLE;
        else
          next_state = IDLE;
      end

      RX_PREAMBLE:
      begin
        if(rx_dv_dly2 == 1'b0)
          next_state = IDLE;
        else if((rx_data_dly2 == 8'hd5) && (cnt_preamble > 4'd5))
          next_state = RX_ETH;
        else if(cnt_preamble > 4'd7)
          next_state = RX_WAIT_END;
        else
          next_state = RX_PREAMBLE;
      end

      RX_ETH:
      begin
        if(rx_dv_dly2 == 1'b0)
          next_state = IDLE;
        else if(cnt_eth == 4'd13)
        begin
          if(eth_is_arp && eth_for_local_or_bcast)
            next_state = RX_ARP;
          else
            next_state = RX_WAIT_END;
        end
        else
          next_state = RX_ETH;
      end

      RX_ARP:
      begin
        if(rx_dv_dly2 == 1'b0)
          next_state = IDLE;
        else if(cnt_arp == 5'd27)
          next_state = RX_CHECK;
        else
          next_state = RX_ARP;
      end

      RX_CHECK:
      begin
        if(rx_dv_dly2 == 1'b0)
          next_state = IDLE;
        else
          next_state = RX_WAIT_END;
      end

      RX_WAIT_END:
      begin
        if(rx_dv_dly2 == 1'b0)
          next_state = IDLE;
        else
          next_state = RX_WAIT_END;
      end

      default:
        next_state = IDLE;
    endcase
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      cnt_preamble <= 4'd0;
    else if(curr_state == RX_PREAMBLE && rx_data_dly2 == 8'h55)
      cnt_preamble <= cnt_preamble + 1'b1;
    else
      cnt_preamble <= 4'd0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      cnt_eth <= 4'd0;
    else if(curr_state == RX_ETH)
      cnt_eth <= cnt_eth + 1'b1;
    else
      cnt_eth <= 4'd0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      cnt_arp <= 5'd0;
    else if(curr_state == RX_ARP)
      cnt_arp <= cnt_arp + 1'b1;
    else
      cnt_arp <= 5'd0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
    begin
      rx_dst_mac  <= 48'd0;
      rx_src_mac  <= 48'd0;
      rx_eth_type <= 16'd0;
    end
    else if(curr_state == RX_ETH)
    begin
      case(cnt_eth)
        4'd0:  rx_dst_mac[47:40] <= rx_data_dly2;
        4'd1:  rx_dst_mac[39:32] <= rx_data_dly2;
        4'd2:  rx_dst_mac[31:24] <= rx_data_dly2;
        4'd3:  rx_dst_mac[23:16] <= rx_data_dly2;
        4'd4:  rx_dst_mac[15:8]  <= rx_data_dly2;
        4'd5:  rx_dst_mac[7:0]   <= rx_data_dly2;
        4'd6:  rx_src_mac[47:40] <= rx_data_dly2;
        4'd7:  rx_src_mac[39:32] <= rx_data_dly2;
        4'd8:  rx_src_mac[31:24] <= rx_data_dly2;
        4'd9:  rx_src_mac[23:16] <= rx_data_dly2;
        4'd10: rx_src_mac[15:8]  <= rx_data_dly2;
        4'd11: rx_src_mac[7:0]   <= rx_data_dly2;
        4'd12: rx_eth_type[15:8] <= rx_data_dly2;
        4'd13: rx_eth_type[7:0]  <= rx_data_dly2;
        default: ;
      endcase
    end
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
    begin
      arp_htype <= 16'd0;
      arp_ptype <= 16'd0;
      arp_hlen  <= 8'd0;
      arp_plen  <= 8'd0;
      arp_oper  <= 16'd0;
      arp_sha   <= 48'd0;
      arp_spa   <= 32'd0;
      arp_tha   <= 48'd0;
      arp_tpa   <= 32'd0;
    end
    else if(curr_state == RX_ARP)
    begin
      case(cnt_arp)
        5'd0:  arp_htype[15:8] <= rx_data_dly2;
        5'd1:  arp_htype[7:0]  <= rx_data_dly2;
        5'd2:  arp_ptype[15:8] <= rx_data_dly2;
        5'd3:  arp_ptype[7:0]  <= rx_data_dly2;
        5'd4:  arp_hlen        <= rx_data_dly2;
        5'd5:  arp_plen        <= rx_data_dly2;
        5'd6:  arp_oper[15:8]  <= rx_data_dly2;
        5'd7:  arp_oper[7:0]   <= rx_data_dly2;
        5'd8:  arp_sha[47:40]  <= rx_data_dly2;
        5'd9:  arp_sha[39:32]  <= rx_data_dly2;
        5'd10: arp_sha[31:24]  <= rx_data_dly2;
        5'd11: arp_sha[23:16]  <= rx_data_dly2;
        5'd12: arp_sha[15:8]   <= rx_data_dly2;
        5'd13: arp_sha[7:0]    <= rx_data_dly2;
        5'd14: arp_spa[31:24]  <= rx_data_dly2;
        5'd15: arp_spa[23:16]  <= rx_data_dly2;
        5'd16: arp_spa[15:8]   <= rx_data_dly2;
        5'd17: arp_spa[7:0]    <= rx_data_dly2;
        5'd18: arp_tha[47:40]  <= rx_data_dly2;
        5'd19: arp_tha[39:32]  <= rx_data_dly2;
        5'd20: arp_tha[31:24]  <= rx_data_dly2;
        5'd21: arp_tha[23:16]  <= rx_data_dly2;
        5'd22: arp_tha[15:8]   <= rx_data_dly2;
        5'd23: arp_tha[7:0]    <= rx_data_dly2;
        5'd24: arp_tpa[31:24]  <= rx_data_dly2;
        5'd25: arp_tpa[23:16]  <= rx_data_dly2;
        5'd26: arp_tpa[15:8]   <= rx_data_dly2;
        5'd27: arp_tpa[7:0]    <= rx_data_dly2;
        default: ;
      endcase
    end
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
    begin
      arp_req_valid      <= 1'b0;
      arp_req_sender_mac <= 48'd0;
      arp_req_sender_ip  <= 32'd0;
    end
    else if((curr_state == RX_CHECK) && arp_req_match)
    begin
      arp_req_valid      <= 1'b1;
      arp_req_sender_mac <= arp_sha;
      arp_req_sender_ip  <= arp_spa;
    end
    else
      arp_req_valid <= 1'b0;
  end

endmodule

