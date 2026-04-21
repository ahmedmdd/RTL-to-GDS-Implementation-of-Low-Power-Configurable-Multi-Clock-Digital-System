vlib work
vlog  *.*v 
vsim -voptargs=+acc work.system_TOP_TB 
do wave.do
run -all