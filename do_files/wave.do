onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group SYS_TOP /SYS_TB/REF_CLK
add wave -noupdate -expand -group SYS_TOP /SYS_TB/UART_CLK
add wave -noupdate -expand -group SYS_TOP /SYS_TB/TX_CLK
add wave -noupdate -expand -group SYS_TOP /SYS_TB/RST_N
add wave -noupdate -expand -group SYS_TOP /SYS_TB/UART_RX_IN
add wave -noupdate -expand -group SYS_TOP /SYS_TB/UART_TX_O
add wave -noupdate -expand -group SYS_TOP /SYS_TB/parity_error
add wave -noupdate -expand -group SYS_TOP /SYS_TB/framing_error
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/cs
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/ALU_OUT
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/OUT_Valid
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/Address
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/RdData
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/RdData_Valid
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/RX_D_VLD
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/RX_P_DATA
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/TX_D_VLD
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/TX_P_DATA
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/WrData
add wave -noupdate -expand -group SYS_CTRL /SYS_TB/Sys_Top/U0_SYS_CTRL/WrEn
add wave -noupdate -expand -group Regfile -expand /SYS_TB/Sys_Top/U0_RegFile/regArr
add wave -noupdate -group FIFO /SYS_TB/Sys_Top/U0_UART_FIFO/o_r_data
add wave -noupdate -group FIFO /SYS_TB/Sys_Top/U0_UART_FIFO/o_empty
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {329477648 ps} 0}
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
WaveRestoreZoom {329458624 ps} {329641376 ps}
