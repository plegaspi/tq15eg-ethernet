# ==============================================================================
# Vivado TCL Script: Create eth_udp_loopback_rgmii project for MPSoC
# ==============================================================================
# Usage: vivado -mode batch -source create_project.tcl
#    or: source create_project.tcl   (from Vivado TCL console)
# ==============================================================================

# ------------------------------------------------------------------------------
# Configuration — update these for your target board
# ------------------------------------------------------------------------------
set project_name    "eth_udp_loopback_rgmii"
set project_dir     "./eth_udp_loopback_rgmii_tq15eg"
set part            "xczu15eg-ffvb1156-2-i"
;# ^^^ Change this to your actual MPSoC part number

# ------------------------------------------------------------------------------
# Create project
# ------------------------------------------------------------------------------
create_project ${project_name} ${project_dir} -part ${part} -force

# ------------------------------------------------------------------------------
# Add RTL source files
# ------------------------------------------------------------------------------
set src_dir "eth_udp_loopback_rgmii.srcs/sources_1"

add_files -norecurse [list \
    ${src_dir}/top/eth_udp_loopback_rgmii.v \
    ${src_dir}/eth_udp_gmii/eth_udp_rx_gmii.v \
    ${src_dir}/eth_udp_gmii/eth_udp_tx_gmii.v \
    ${src_dir}/eth_udp_gmii/eth_arp_rx_gmii.v \
    ${src_dir}/eth_udp_gmii/eth_arp_tx_gmii.v \
    ${src_dir}/eth_udp_gmii/crc32_d8.v \
    ${src_dir}/eth_udp_gmii/ip_checksum.v \
    ${src_dir}/eth_udp_gmii/mdio_init_rtl8211f.v \
    ${src_dir}/gmii_rgmii_gmii/rgmii_to_gmii.v \
    ${src_dir}/gmii_rgmii_gmii/gmii_to_rgmii.v \
]

set_property top eth_udp_loopback_rgmii [current_fileset]

# ------------------------------------------------------------------------------
# Add constraints
# ------------------------------------------------------------------------------
add_files -fileset constrs_1 -norecurse \
    eth_udp_loopback_rgmii.srcs/constrs_1/new/io.xdc

# ------------------------------------------------------------------------------
# Run settings: disable incremental synthesis checkpoint dependence
# ------------------------------------------------------------------------------
catch {set_property AUTO_INCREMENTAL_CHECKPOINT false [get_runs synth_1]}
catch {set_property WRITE_INCR_SYNTH_DCP false [get_runs synth_1]}
catch {set_property INCREMENTAL_CHECKPOINT "" [get_runs synth_1]}

# ------------------------------------------------------------------------------
# Create IP: clk_wiz_0 — MMCM, 125 MHz in → two 125 MHz outputs (0° and 90°)
# ------------------------------------------------------------------------------
create_ip -name clk_wiz -vendor xilinx.com -library ip -version 6.0 \
    -module_name clk_wiz_0

# Keep all clk_wiz settings in one dict to avoid stale/partial configs.
set clk_wiz_cfg [list \
    CONFIG.PRIMITIVE                   {MMCM} \
    CONFIG.PRIM_IN_FREQ                {125} \
    CONFIG.USE_PHASE_ALIGNMENT         {true} \
    CONFIG.USE_RESET                   {false} \
    CONFIG.USE_LOCKED                  {true} \
    CONFIG.NUM_OUT_CLKS                {2} \
    CONFIG.CLKOUT1_USED                {true} \
    CONFIG.CLKOUT1_REQUESTED_OUT_FREQ  {125} \
    CONFIG.CLKOUT1_REQUESTED_PHASE     {0} \
    CONFIG.CLKOUT2_USED                {true} \
    CONFIG.CLKOUT2_REQUESTED_OUT_FREQ  {125} \
    CONFIG.CLKOUT2_REQUESTED_PHASE     {90} \
]
set_property -dict $clk_wiz_cfg [get_ips clk_wiz_0]

puts " clk_wiz_0 config: CLKOUT1=125MHz@0deg, CLKOUT2=125MHz@90deg"

reset_target all [get_ips clk_wiz_0]
generate_target all [get_ips clk_wiz_0]

# ------------------------------------------------------------------------------
# Create IP: eth_data_buf — FIFO, 8-bit, depth 2048, FWFT, common clock BRAM
# ------------------------------------------------------------------------------
create_ip -name fifo_generator -vendor xilinx.com -library ip -version 13.2 \
    -module_name eth_data_buf

set_property -dict [list \
    CONFIG.Fifo_Implementation    {Common_Clock_Block_RAM} \
    CONFIG.Input_Data_Width       {8} \
    CONFIG.Input_Depth            {2048} \
    CONFIG.Output_Data_Width      {8} \
    CONFIG.Output_Depth           {2048} \
    CONFIG.Performance_Options    {First_Word_Fall_Through} \
    CONFIG.Reset_Type             {Asynchronous_Reset} \
    CONFIG.Full_Flags_Reset_Value {0} \
    CONFIG.Data_Count             {false} \
    CONFIG.Data_Count_Width       {12} \
    CONFIG.Read_Data_Count        {false} \
    CONFIG.Read_Data_Count_Width  {12} \
    CONFIG.Write_Data_Count       {false} \
    CONFIG.Write_Data_Count_Width {12} \
] [get_ips eth_data_buf]

reset_target all [get_ips eth_data_buf]
generate_target all [get_ips eth_data_buf]

# ------------------------------------------------------------------------------
# Create IP: eth_msg_buf — FIFO, 112-bit, depth 32, standard, common clock BRAM
# ------------------------------------------------------------------------------
create_ip -name fifo_generator -vendor xilinx.com -library ip -version 13.2 \
    -module_name eth_msg_buf

set_property -dict [list \
    CONFIG.Fifo_Implementation    {Common_Clock_Block_RAM} \
    CONFIG.Input_Data_Width       {112} \
    CONFIG.Input_Depth            {32} \
    CONFIG.Output_Data_Width      {112} \
    CONFIG.Output_Depth           {32} \
    CONFIG.Performance_Options    {Standard_FIFO} \
    CONFIG.Reset_Type             {Asynchronous_Reset} \
    CONFIG.Full_Flags_Reset_Value {0} \
    CONFIG.Data_Count             {true} \
    CONFIG.Data_Count_Width       {5} \
    CONFIG.Read_Data_Count        {false} \
    CONFIG.Read_Data_Count_Width  {5} \
    CONFIG.Write_Data_Count       {false} \
    CONFIG.Write_Data_Count_Width {5} \
] [get_ips eth_msg_buf]

reset_target all [get_ips eth_msg_buf]
generate_target all [get_ips eth_msg_buf]

# ------------------------------------------------------------------------------
# Ensure generated IP sources are visible to synthesis
# ------------------------------------------------------------------------------
update_compile_order -fileset sources_1

# ------------------------------------------------------------------------------
# Done
# ------------------------------------------------------------------------------
puts "================================================================"
puts " Project created: ${project_dir}/${project_name}.xpr"
puts " Target device:   ${part}"
puts ""
puts " NEXT STEPS:"
puts "   1. Replace io.xdc with your new constraints file"
puts "   2. Verify the 'part' variable matches your MPSoC"
puts "   3. Run synthesis and implementation"
puts "================================================================"


