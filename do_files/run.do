vlib work
vlog ../RTL/*/*.*v
vsim -voptargs=+acc work.SYS_TB
#add wave *
do wave.do 
run -all
