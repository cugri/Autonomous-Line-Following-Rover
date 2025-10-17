`timescale 1ns / 1ps
module motor_module
(
    input  wire        clk,          // 100 MHz
    input  wire [5:0]  motor_control,
    output reg  IN1,
    output reg  IN2,
    output reg  IN3,
    output reg  IN4,
    output reg  ENA,
    output reg  ENB
);

  // ───────── PWM timing constants (compile-time) ─────────
  // 100 MHz / 20 kHz  = 5 000 clock ticks
  localparam integer PWM_PERIOD    = 13'd5_000;   // 20 kHz frame
  localparam integer DUTY_75_COUNT = 13'd3_750;   // 75 % of 5 000

  // ───────── PWM counter ─────────
  reg [12:0] pwm_cnt = 13'd0;                     // fits 0…4 999

  always @(posedge clk) begin
    pwm_cnt <= (pwm_cnt == PWM_PERIOD-1) ? 13'd0 : pwm_cnt + 13'd1;
  end

  wire pwm_75 = (pwm_cnt < DUTY_75_COUNT);        // high 75 %, low 25 %

  // ───────── outputs ─────────
  always @(posedge clk) begin
    // direction lines follow control bits directly
    IN1 <= motor_control[0];
    IN2 <= motor_control[1];
    IN3 <= motor_control[3];
    IN4 <= motor_control[4];

    // enable lines: PWM when bit = 1, otherwise forced low
    ENA <= motor_control[2] ? pwm_75 : 1'b0;
    ENB <= motor_control[5] ? pwm_75 : 1'b0;
  end
endmodule
