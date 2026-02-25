/////////////////////////////////////////////////////////////////////////////////
// ARP TX module, GMII interface
/////////////////////////////////////////////////////////////////////////////////

module eth_arp_tx_gmii(
  input         clk125m,
  input         reset_p,

  input         tx_en_pulse,
  output reg    tx_done,

  input  [47:0] dst_mac,
  input  [31:0] dst_ip,
  input  [47:0] src_mac,
  input  [31:0] src_ip,

  output reg    gmii_txen,
  output reg [7:0] gmii_txd
);

  localparam [7:0] ETH_TYPE_ARP_H = 8'h08;
  localparam [7:0] ETH_TYPE_ARP_L = 8'h06;

  localparam [8:0]
    IDLE         = 9'b000000001,
    TX_PREAMBLE  = 9'b000000010,
    TX_ETH_HDR   = 9'b000000100,
    TX_ARP_DATA  = 9'b000001000,
    TX_PAD       = 9'b000010000,
    TX_CRC       = 9'b000100000,
    TX_DELAY     = 9'b001000000;

  reg  [8:0] curr_state;
  reg  [8:0] next_state;

  reg  [47:0] dst_mac_reg;
  reg  [31:0] dst_ip_reg;
  reg  [47:0] src_mac_reg;
  reg  [31:0] src_ip_reg;

  reg  [3:0]  cnt_preamble;
  reg  [3:0]  cnt_eth_hdr;
  reg  [4:0]  cnt_arp_data;
  reg  [4:0]  cnt_pad;
  reg  [1:0]  cnt_crc;
  reg  [7:0]  cnt_delay;

  reg         tx_en;
  reg  [7:0]  tx_data;

  reg         crc_init;
  reg         crc_en_temp;
  reg         crc_en;
  reg  [7:0]  crc_in;
  wire [31:0] crc_result;
  wire        crc_state;

  reg         tx_en_dly1;
  reg  [7:0]  tx_data_dly1;
  reg         crc_state_dly1;
  reg         crc_state_dly2;
  reg  [1:0]  cnt_crc_dly1;
  reg  [1:0]  cnt_crc_dly2;
  reg  [7:0]  gmii_txd_renewcrc;
  reg         gmii_txen_renewcrc;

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
        if(tx_en_pulse)
          next_state = TX_PREAMBLE;
        else
          next_state = IDLE;
      end

      TX_PREAMBLE:
      begin
        if(cnt_preamble == 4'd7)
          next_state = TX_ETH_HDR;
        else
          next_state = TX_PREAMBLE;
      end

      TX_ETH_HDR:
      begin
        if(cnt_eth_hdr == 4'd13)
          next_state = TX_ARP_DATA;
        else
          next_state = TX_ETH_HDR;
      end

      TX_ARP_DATA:
      begin
        if(cnt_arp_data == 5'd27)
          next_state = TX_PAD;
        else
          next_state = TX_ARP_DATA;
      end

      TX_PAD:
      begin
        if(cnt_pad == 5'd17)
          next_state = TX_CRC;
        else
          next_state = TX_PAD;
      end

      TX_CRC:
      begin
        if(cnt_crc == 2'd3)
          next_state = TX_DELAY;
        else
          next_state = TX_CRC;
      end

      TX_DELAY:
      begin
        if(cnt_delay == 8'd64)
          next_state = IDLE;
        else
          next_state = TX_DELAY;
      end

      default:
        next_state = IDLE;
    endcase
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
    begin
      dst_mac_reg <= 48'd0;
      dst_ip_reg  <= 32'd0;
      src_mac_reg <= 48'd0;
      src_ip_reg  <= 32'd0;
    end
    else if(tx_en_pulse)
    begin
      dst_mac_reg <= dst_mac;
      dst_ip_reg  <= dst_ip;
      src_mac_reg <= src_mac;
      src_ip_reg  <= src_ip;
    end
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      cnt_preamble <= 4'd0;
    else if(curr_state == TX_PREAMBLE)
      cnt_preamble <= cnt_preamble + 1'b1;
    else
      cnt_preamble <= 4'd0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      cnt_eth_hdr <= 4'd0;
    else if(curr_state == TX_ETH_HDR)
      cnt_eth_hdr <= cnt_eth_hdr + 1'b1;
    else
      cnt_eth_hdr <= 4'd0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      cnt_arp_data <= 5'd0;
    else if(curr_state == TX_ARP_DATA)
      cnt_arp_data <= cnt_arp_data + 1'b1;
    else
      cnt_arp_data <= 5'd0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      cnt_pad <= 5'd0;
    else if(curr_state == TX_PAD)
      cnt_pad <= cnt_pad + 1'b1;
    else
      cnt_pad <= 5'd0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      cnt_crc <= 2'd0;
    else if(curr_state == TX_CRC)
      cnt_crc <= cnt_crc + 1'b1;
    else
      cnt_crc <= 2'd0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      cnt_delay <= 8'd0;
    else if(curr_state == TX_DELAY)
      cnt_delay <= cnt_delay + 1'b1;
    else
      cnt_delay <= 8'd0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
    begin
      tx_en   <= 1'b0;
      tx_data <= 8'h00;
    end
    else
    begin
      case(curr_state)
        IDLE:
        begin
          tx_en   <= 1'b0;
          tx_data <= 8'h00;
        end

        TX_PREAMBLE:
        begin
          tx_en <= 1'b1;
          if(cnt_preamble <= 4'd6)
            tx_data <= 8'h55;
          else
            tx_data <= 8'hd5;
        end

        TX_ETH_HDR:
        begin
          tx_en <= 1'b1;
          case(cnt_eth_hdr)
            4'd0:   tx_data <= dst_mac_reg[47:40];
            4'd1:   tx_data <= dst_mac_reg[39:32];
            4'd2:   tx_data <= dst_mac_reg[31:24];
            4'd3:   tx_data <= dst_mac_reg[23:16];
            4'd4:   tx_data <= dst_mac_reg[15:8];
            4'd5:   tx_data <= dst_mac_reg[7:0];
            4'd6:   tx_data <= src_mac_reg[47:40];
            4'd7:   tx_data <= src_mac_reg[39:32];
            4'd8:   tx_data <= src_mac_reg[31:24];
            4'd9:   tx_data <= src_mac_reg[23:16];
            4'd10:  tx_data <= src_mac_reg[15:8];
            4'd11:  tx_data <= src_mac_reg[7:0];
            4'd12:  tx_data <= ETH_TYPE_ARP_H;
            4'd13:  tx_data <= ETH_TYPE_ARP_L;
            default:tx_data <= 8'h00;
          endcase
        end

        TX_ARP_DATA:
        begin
          tx_en <= 1'b1;
          case(cnt_arp_data)
            5'd0:   tx_data <= 8'h00; // htype: Ethernet
            5'd1:   tx_data <= 8'h01;
            5'd2:   tx_data <= 8'h08; // ptype: IPv4
            5'd3:   tx_data <= 8'h00;
            5'd4:   tx_data <= 8'h06; // hlen
            5'd5:   tx_data <= 8'h04; // plen
            5'd6:   tx_data <= 8'h00; // oper: reply
            5'd7:   tx_data <= 8'h02;
            5'd8:   tx_data <= src_mac_reg[47:40];
            5'd9:   tx_data <= src_mac_reg[39:32];
            5'd10:  tx_data <= src_mac_reg[31:24];
            5'd11:  tx_data <= src_mac_reg[23:16];
            5'd12:  tx_data <= src_mac_reg[15:8];
            5'd13:  tx_data <= src_mac_reg[7:0];
            5'd14:  tx_data <= src_ip_reg[31:24];
            5'd15:  tx_data <= src_ip_reg[23:16];
            5'd16:  tx_data <= src_ip_reg[15:8];
            5'd17:  tx_data <= src_ip_reg[7:0];
            5'd18:  tx_data <= dst_mac_reg[47:40];
            5'd19:  tx_data <= dst_mac_reg[39:32];
            5'd20:  tx_data <= dst_mac_reg[31:24];
            5'd21:  tx_data <= dst_mac_reg[23:16];
            5'd22:  tx_data <= dst_mac_reg[15:8];
            5'd23:  tx_data <= dst_mac_reg[7:0];
            5'd24:  tx_data <= dst_ip_reg[31:24];
            5'd25:  tx_data <= dst_ip_reg[23:16];
            5'd26:  tx_data <= dst_ip_reg[15:8];
            5'd27:  tx_data <= dst_ip_reg[7:0];
            default:tx_data <= 8'h00;
          endcase
        end

        TX_PAD:
        begin
          tx_en   <= 1'b1;
          tx_data <= 8'h00;
        end

        TX_CRC:
        begin
          tx_en   <= 1'b1;
          tx_data <= 8'h00;
        end

        default:
        begin
          tx_en   <= 1'b0;
          tx_data <= 8'h00;
        end
      endcase
    end
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      crc_init <= 1'b0;
    else if(tx_en_pulse && (curr_state == IDLE))
      crc_init <= 1'b1;
    else
      crc_init <= 1'b0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      crc_en_temp <= 1'b0;
    else if((curr_state == TX_ETH_HDR) || (curr_state == TX_ARP_DATA) || (curr_state == TX_PAD))
      crc_en_temp <= 1'b1;
    else
      crc_en_temp <= 1'b0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      crc_en <= 1'b0;
    else if(crc_en_temp)
      crc_en <= 1'b1;
    else
      crc_en <= 1'b0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      crc_in <= 8'h00;
    else if(crc_en_temp)
      crc_in <= tx_data;
  end

  crc32_d8 crc32_d8(
    .clk        (clk125m    ),
    .reset_p    (reset_p    ),
    .data       (crc_in     ),
    .crc_init   (crc_init   ),
    .crc_en     (crc_en     ),
    .crc_result (crc_result )
  );

  assign crc_state = (curr_state == TX_CRC);

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
    begin
      tx_en_dly1   <= 1'b0;
      tx_data_dly1 <= 8'h00;
    end
    else
    begin
      tx_en_dly1   <= tx_en;
      tx_data_dly1 <= tx_data;
    end
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
    begin
      crc_state_dly1 <= 1'b0;
      crc_state_dly2 <= 1'b0;
      cnt_crc_dly1   <= 2'd0;
      cnt_crc_dly2   <= 2'd0;
    end
    else
    begin
      crc_state_dly1 <= crc_state;
      crc_state_dly2 <= crc_state_dly1;
      cnt_crc_dly1   <= cnt_crc;
      cnt_crc_dly2   <= cnt_crc_dly1;
    end
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      gmii_txd_renewcrc <= 8'h00;
    else if(crc_state_dly2)
    begin
      case(cnt_crc_dly2)
        2'd0: gmii_txd_renewcrc <= crc_result[7:0];
        2'd1: gmii_txd_renewcrc <= crc_result[15:8];
        2'd2: gmii_txd_renewcrc <= crc_result[23:16];
        2'd3: gmii_txd_renewcrc <= crc_result[31:24];
      endcase
    end
    else
      gmii_txd_renewcrc <= tx_data_dly1;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      gmii_txen_renewcrc <= 1'b0;
    else if(tx_en_dly1)
      gmii_txen_renewcrc <= 1'b1;
    else
      gmii_txen_renewcrc <= 1'b0;
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
    begin
      gmii_txen <= 1'b0;
      gmii_txd  <= 8'h00;
    end
    else
    begin
      gmii_txen <= gmii_txen_renewcrc;
      gmii_txd  <= gmii_txd_renewcrc;
    end
  end

  always@(posedge clk125m or posedge reset_p)
  begin
    if(reset_p)
      tx_done <= 1'b0;
    else if(curr_state == TX_CRC && cnt_crc == 2'd3)
      tx_done <= 1'b1;
    else
      tx_done <= 1'b0;
  end

endmodule

