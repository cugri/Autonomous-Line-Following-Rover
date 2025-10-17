# Clock signal
    set_property PACKAGE_PIN W5 [get_ports clk]							
	set_property IOSTANDARD LVCMOS33 [get_ports clk]
	create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

#LEFT SENSOR
##Sch name = JC1
    set_property PACKAGE_PIN K17 [get_ports {sensor_left}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {sensor_left}]
					
#MIDDLE SENSOR
##Sch name = JC7
    set_property PACKAGE_PIN L17 [get_ports {sensor_center}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {sensor_center}]

#RIGHT SENSOR
##Sch name = JC2
    set_property PACKAGE_PIN M18 [get_ports {sensor_right}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {sensor_right}]
	#FAR RIGHT SENSOR
##Sch name = JC3
    set_property PACKAGE_PIN N17 [get_ports {sensor_far_right}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {sensor_far_right}]
	
#Pmod Header JA
#MOTOR 1
    set_property PACKAGE_PIN H1 [get_ports {IN1}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {IN1}]
	
	set_property PACKAGE_PIN J1 [get_ports {IN2}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {IN2}]

##Sch name = JA3
    set_property PACKAGE_PIN J2 [get_ports {ENA}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {ENA}]
	
#MOTOR 2
	set_property PACKAGE_PIN L2 [get_ports {IN3}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {IN3}]
	
	set_property PACKAGE_PIN G2 [get_ports {IN4}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {IN4}]
	
##Sch name = JA9
    set_property PACKAGE_PIN H2 [get_ports {ENB}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {ENB}]
	
	##Pmod Header JB
	#reciever
##Sch name = JB1
set_property PACKAGE_PIN A14 [get_ports {signal_in}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {signal_in}]
	
	#emitter
##Sch name = JB2
set_property PACKAGE_PIN A16 [get_ports {signal_out}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {signal_out}]
	
	#Servo1 arm
	##Sch name = JB8 
    set_property PACKAGE_PIN A17 [get_ports {servo1_pwm}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {servo1_pwm}]
	
	#Servo2 grabber
##Sch name = JB9
    set_property PACKAGE_PIN C15 [get_ports {servo2_pwm}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {servo2_pwm}]
	
	#box detector
##Sch name = JB7
set_property PACKAGE_PIN A15 [get_ports {box}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {box}]
	
	#LED 1
	set_property PACKAGE_PIN U16 [get_ports {LED1}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED1}]
	#LED 2
set_property PACKAGE_PIN E19 [get_ports {LED2}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED2}]
	#LED 3
set_property PACKAGE_PIN U19 [get_ports {LED3}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED3}]