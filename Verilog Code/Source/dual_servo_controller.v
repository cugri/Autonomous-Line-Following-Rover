`timescale 1ns/1ps
module dual_servo_controller (
    input  wire        clk,          // 100 MHz Basys-3 clock
    input  wire [7:0]  angle1,       // allowed: 150, 15, 50
    input  wire [7:0]  angle2,       // allowed:  90, 170
    output reg         servo1_pwm,
    output reg         servo2_pwm
);

  // ────────────────── design constants (compile-time) ──────────────────
  localparam [20:0] PWM_PERIOD  = 21'd2_000_000;   // 20 ms @ 100 MHz
  parameter PW1_150     = 146_296;   // ≈1.278 ms
  parameter PW1_015     = 50_000;   // ≈1.083 ms
  parameter PW1_050     = 75_926;   // ≈1.278 ms
  parameter PW1_000     = 0;
  parameter PW2_090     = 100_000;   // 1.5 ms
  parameter PW2_170     = 170_000;   // ≈1.944 ms
  parameter PW2_000     = 0;

  // ────────────────── registers (with power-on defaults) ───────────────
  reg [20:0] counter      = 21'd0;        // starts at 0
  reg [20:0] pulse1_width = PW1_000;      // default angle1 = 150°
  reg [20:0] pulse2_width = PW2_000;      // default angle2 =  90°

  // ────────────────── sequential logic ─────────────────────────────────
  always @(posedge clk) begin
    // --- lookup tables: no multiplies/divides in hardware --------------
    case (angle1)
      8'd150 : pulse1_width <= PW1_150;
      8'd15  : pulse1_width <= PW1_015;
      8'd50  : pulse1_width <= PW1_050;
      8'd0 : pulse1_width<= PW1_000;
      default: pulse1_width <= pulse1_width;   // hold last valid value
    endcase

    case (angle2)
      8'd90  : pulse2_width <= PW2_090;
      8'd170 : pulse2_width <= PW2_170;
      8'd0 : pulse2_width<= PW2_000;
      default: pulse2_width <= pulse2_width;
    endcase

    // --- modulo-PWM_PERIOD free-running counter ------------------------
    counter <= (counter == PWM_PERIOD - 1) ? 21'd0 : counter + 1'd1;

    // --- drive PWM outputs --------------------------------------------
    servo1_pwm <= (counter < pulse1_width)? 1'b1 : 1'b0;
    servo2_pwm <= (counter < pulse2_width)? 1'b1 : 1'b0;
  end

endmodule
