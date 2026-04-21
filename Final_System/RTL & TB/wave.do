onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group clks /system_TOP_TB/UART_CLK_TB
add wave -noupdate -expand -group clks /system_TOP_TB/REF_CLK_TB
add wave -noupdate -expand -group rst /system_TOP_TB/RST_N_TB
add wave -noupdate -expand -group cmds /system_TOP_TB/ALU_W_N_OP_CMD
add wave -noupdate -expand -group cmds /system_TOP_TB/ALU_W_OP_CMD
add wave -noupdate -expand -group cmds /system_TOP_TB/RF_Rd_CMD
add wave -noupdate -expand -group cmds /system_TOP_TB/RF_Wr_CMD
add wave -noupdate -expand -group sys_top /system_TOP_TB/UART_RX_IN_TB
add wave -noupdate -expand -group sys_top /system_TOP_TB/UART_TX_O_TB
add wave -noupdate -expand -group sys_top /system_TOP_TB/framing_error_TB
add wave -noupdate -expand -group sys_top /system_TOP_TB/parity_error_TB
add wave -noupdate -expand -group ALU -radix decimal /system_TOP_TB/loaded_alu_out
add wave -noupdate -expand -group ALU -radix decimal /system_TOP_TB/CHECK_ALU_OUT/A
add wave -noupdate -expand -group ALU -radix decimal /system_TOP_TB/CHECK_ALU_OUT/B
add wave -noupdate -expand -group ALU /system_TOP_TB/DUT/ALU_FUN
add wave -noupdate -expand -group ALU -radix decimal /system_TOP_TB/DUT/ALU_OUT
add wave -noupdate -expand -group RF_RD /system_TOP_TB/DUT/RdEn
add wave -noupdate -expand -group RF_RD /system_TOP_TB/DUT/RdData_Valid
add wave -noupdate -expand -group RF_RD /system_TOP_TB/DUT/REG_FILE_ADDR
add wave -noupdate -expand -group RF_WR -radix binary /system_TOP_TB/DUT/WrData
add wave -noupdate -expand -group RF_WR /system_TOP_TB/DUT/WrEn
add wave -noupdate -radix decimal /system_TOP_TB/correct_count
add wave -noupdate -radix decimal /system_TOP_TB/wrong_count
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {2937626915 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {3948217996 ps} {3951842138 ps}
