`timescale 1ns/1ps

module top_module(
    input wire clk,
    input wire signal_in,//reciever
    input wire sensor_left,
    input wire sensor_center,
    input wire sensor_right,
    input wire sensor_far_right,
    output wire LED1,
    output wire LED2,
    output wire LED3,
    output wire IN1,
    output wire IN2,
    output wire IN3,
    output wire IN4,
    output wire ENA,
    output wire ENB,
    output wire signal_out,//emitter
    output wire servo1_pwm,
    output wire servo2_pwm,
    input wire box
);
    wire [3:0] sensor_output;
    wire [0:0] box_output;
    wire [2:0] signal_re;
    wire [5:0] motor_control;
    wire [7:0] servo1_angle;
    wire [7:0] servo2_angle;
    wire [1:0] select_freq;
    //wire sensor_backwards;
    frequency_detector frequency_detector_inst(
        .clk(clk),
        .signal_in(signal_in),
        .signal(signal_re),
        .LED1(LED1),
        .LED2(LED2),
        .LED3(LED3)
    );
    // Instantiate Sensor_module
    Sensor_module sensor_module_inst (
        .sensor_left(sensor_left),
        .sensor_center(sensor_center),
        .sensor_right(sensor_right),
        .sensor_far_right(sensor_far_right),
        .sensor_output(sensor_output),
        .box(box),
        .box_output(box_output)
    );
 
    // Instantiate state_machine
    state_machine state_machine_inst (
        .clk(clk),
        .sensor_input(sensor_output),
        .motor_control(motor_control),
        .signal_re(signal_re),
        .servo2_angle(servo2_angle),
        .servo1_angle(servo1_angle),
        .select_freq(select_freq),
        .box_input(box_output)
    );
    
    dual_servo_controller dual_servo_controller_inst(
        .clk(clk),
        .servo1_pwm(servo1_pwm),
        .servo2_pwm(servo2_pwm),
        .angle1(servo1_angle),
        .angle2(servo2_angle)
        
    );

    //Instantiate motor_module
    motor_module motor_module_inst (
        .clk(clk),
        .motor_control(motor_control),
        .IN1(IN1),
        .IN2(IN2),
        .IN3(IN3),
        .IN4(IN4),
        .ENA(ENA),
        .ENB(ENB)
    );
    
    freq_emitter freq_emitter_inst(
        .clk(clk),
        .select_freq(select_freq),
        .signal_out(signal_out)
    );
endmodule
