`timescale 1ns/1ps
module Sensor_module(
    input wire sensor_left,
    input wire sensor_center,
    input wire sensor_right,
    input wire sensor_far_right,
    input wire box,
    output [3:0] sensor_output,
    output box_output
);

    assign sensor_output[0] = sensor_left;
    assign sensor_output[1] = sensor_center;
    assign sensor_output[2] = sensor_right;
    assign sensor_output[3] = sensor_far_right;
    assign box_output=box;
    //assign sensor_backwards = back_sensor;

endmodule
