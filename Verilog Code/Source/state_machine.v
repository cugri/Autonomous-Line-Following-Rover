`timescale 1ns/1ps
module state_machine(
    input wire clk,
    input wire [3:0] sensor_input,//metal detecting
    input wire [2:0]signal_re,//signal recieved
    output reg [5:0] motor_control,
    output reg [7:0] servo1_angle,//0-180
    output reg [7:0] servo2_angle,//0-180
    output reg [1:0] select_freq,//1,2 or 3
    output reg out3v,
    input wire box_input
    
);
    reg [5:0] state;
    reg [33:0] timer;
    reg [33:0] timer_s;
    reg [33:0] timer_t;
    reg [33:0] timer_r;
    reg [1:0] freq;
    // State encoding
    parameter WAITS = 1, GS1 = 2, GS2 = 3, GS3 = 4, FLWL1 = 5, FLWL2=6 ,FLWL3=7 ,FLWL2INT=8,INT3=9,FLW3E=10,TURN90=11, FLWBD=12,BD1=13,BD2=14,TURN180=15,FLWTINT=16,TURN90INT=17,GFLTB=18,DB1=19,DB2=20,DB3=21,TURN180AB=22,FLWLABD=23,TURN90F=24,FLWF=25,FINAL=26;

    initial begin
        timer <= 0;
        timer_s<=0;
        timer_t<=0;
        timer_r<=0;
        servo1_angle<=0;
        servo2_angle<=0;
        state <= WAITS;
        motor_control[0] <= 0; // IN1
        motor_control[1] <= 0; //IN2
        motor_control[2] <= 0; //ENA
        motor_control[3] <= 0; //IN3
        motor_control[4] <= 0; //IN4
        motor_control[5] <= 0; //ENB
    end

    always @(posedge clk) begin
        case (state)
            WAITS: begin // WAIT UNTILL SIGNAL DETECTED
                if (signal_re == 3'b100) begin // 1khz detected
                    timer<=100_000_000;
                    freq<=1;
                    state<=GS1;
                end else if(signal_re == 3'b010) begin // 2khz detected
                    timer<=100_000_000; // prev 1
                    freq<=2;
                    state<=GS2;
                end else if(signal_re == 3'b001) begin // 3khz detected
                    timer<=100_000_000;
                    freq<=3;
                    state<=GS3;
                end
                   
            end
            GS1: begin // GO STRAIGHT FOR A TIME 1KHZ
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                if(timer>0)begin
                    timer<=timer-1;
                end else begin
                    state <= FLWL1;
                end
            end
            GS2: begin // GO STRAIGHT FOR A TIME 2KHZ
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                if(timer>0)begin
                    timer<=timer-1;
                end else begin
                    state <= FLWL2;
                end
            end
            GS3: begin // GO STRAIGHT FOR A TIME 3KHZ
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                if(timer>0)begin
                    timer<=timer-1;
                end else if(sensor_input[3]==1'b0)begin
                    state <= FLWL3;
                    timer_t<=50_000_000;
                end
            end
            FLWL1: begin // FOLLOW LINE TILL FAR RIGHT SENSOR TRIGGERED THAN GO TO 90 DEGREE TURN 1KHZ
                if(sensor_input[3]==1'b0) begin
                timer<=50_000_000;
                state<=TURN90;
                timer_t<=15_000_000;
                end else begin
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                end
                
            end
            FLWL2: begin // FOLLOW LINE UNTILL INT THAN CHANGE TO FLWL2INT  2KHZ
            if (sensor_input[3]==1'b0) begin
                        timer_t<=50_000_000;
                        state<=FLWL2INT;
            end else begin
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                end
            end
            FLWL3: begin // FOLLOW LINE UNTILL INT TRIGGERED THAN CHANGE TO INT3
            if(timer_t>0)begin
            timer_t<=timer_t-1;
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
            end else if (sensor_input[3]==1'b0) begin
                  timer<=50_000_000; // pre 75
                  state<=INT3;
                end else begin
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                end
            end
            FLWL2INT: begin // FOLLOW LINE UNTILL FAR RIGHT SENSOR TRIGGERED THAN CHANGE TO TURN90
            if(timer_t>0)begin
                timer_t<=timer_t-1;
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
            end else if(sensor_input[3]==1'b0) begin
                timer<=50_000_000;
                state<=TURN90;
                timer_t<=15_000_000;
                end else begin
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                end
            end
            
            INT3: begin // STRAIGHT FOR 0.5 SECONDS THAN CHANGE TO FLW3E
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                if(timer>0)begin
                    timer<=timer-1;
                end else begin
                    state <= FLW3E;
                end
            end
            FLW3E: begin // FOLLOW LINE UNTILL FAR RIGHT SENSOR TRIGGERED THAN CHANGE TO TURN90
                 if(sensor_input[3]==1'b0) begin
                 timer<=50_000_000;
                 timer_t<=15_000_000;
                 state<=TURN90;
                end else begin
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                end
            end
            TURN90: begin // 90 DEGREE TURN. BLIND RIGHT FOR 0.25 SECONDS THAN TURN UNTILL ONLY MIDDLE IS ACTIVE THAN 
                if(timer_t>0)begin
                    timer_t<=timer_t-1;
                    motor_control[0] <= 0; // IN1
                    motor_control[1] <= 1; //IN2
                    motor_control[2] <= 1; //ENA
                    motor_control[3] <= 0; //IN3
                    motor_control[4] <= 1; //IN4
                    motor_control[5] <= 1; //ENB
                end else if(timer>0)begin
                    timer<=timer-1;
                    motor_control[0] <= 1; // IN1
                    motor_control[1] <= 0; //IN2
                    motor_control[2] <= 1; //ENA
                    motor_control[3] <= 0; //IN3
                    motor_control[4] <= 1; //IN4
                    motor_control[5] <= 1; //ENB
                end else if(sensor_input[2:0] == 3'b101)begin
                    state <= FLWBD;
                end //else begin
                    //motor_control[0] <= 1; // IN1
                    //motor_control[1] <= 0; //IN2
                    //motor_control[2] <= 1; //ENA
                    //motor_control[3] <= 0; //IN3
                    //motor_control[4] <= 1; //IN4
                    //motor_control[5] <= 1; //ENB
                //end
            end
            FLWBD: begin //FOLLOW LINE UNTILL BOX DETECTED THAN CHANGE TO BOX DETECTED1
            if(box_input==1'b0)begin
                state<=BD1;
                timer<=150_000_000;
                timer_t<=15_000_000;
                timer_s<=75_000_000;
            end else begin
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                end
            end
            BD1: begin // ALL STOP SERVO 1 LOWER DELAY SERVO2 CLOSED CHANGE TO BD2
            if (timer_t>0)begin
                timer_t<=timer_t-1;
                servo2_angle<=90;
                motor_control[0] <= 0; // IN1
                motor_control[1] <= 1; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= 0; //IN3
                motor_control[4] <= 1; //IN4
                motor_control[5] <= 1; //ENB
            end else if(timer_s>0)begin
                timer_s<=timer_s-1;
                motor_control[0] <= 0; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 0; //ENA
                motor_control[3] <= 0; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 0; //ENB
                end else if(timer>0)begin
                    timer<=timer-1;
                    servo1_angle<=15;
                end else begin
                    timer_s<=150_000_000;
                    timer<=100_000_000;
                    state <= BD2;
                end
            end
            BD2: begin // DELAY SERVO1 HIGHER THAN CHANGE TO TURN180
            if (timer>0)begin
            timer<=timer-1;
                motor_control[0] <= 0; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 0; //ENA
                motor_control[3] <= 0; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 0; //ENB
                servo2_angle<=170;
                end else if(timer_s>0)begin
                    timer_s<=timer_s-1;
                end else begin
                    servo1_angle<=150;
                    timer<=100_000_000;
                    timer_t<=50_000_000;
                    timer_s<=150_000_000;
                    timer_r<=35_000_000;                    
                    state <= TURN180;
                end
            end
            TURN180: begin // TURN 180 THAN CHANGE TO FLWINT
            if(timer_s>0)begin
            timer_s<=timer_s-1;
            end else if(timer_t>0)begin
                    timer_t<=timer_t-1;
                    servo1_angle<=0;
                    servo2_angle<=0;
                end else if(timer>0)begin
                        timer<=timer-1;
                        motor_control[0] <= 1; // IN1
                        motor_control[1] <= 0; //IN2
                        motor_control[2] <= 1; //ENA
                        motor_control[3] <= 0; //IN3
                        motor_control[4] <= 1; //IN4
                        motor_control[5] <= 1; //ENB
                    end else if(sensor_input[2:0] == 3'b110)begin
                        state <= FLWTINT;
                    //end else begin
                      //  state <= FLWTINT;
                        //motor_control[0] <= 1; // IN1
                        //motor_control[1] <= 0; //IN2
                        //motor_control[2] <= 1; //ENA
                        //motor_control[3] <= 0; //IN3
                        //motor_control[4] <= 1; //IN4
                        //motor_control[5] <= 1; //ENB
                end
            end
            FLWTINT: begin // FOLLOW THE LINE far right INT DETECTED THAN CHANGE TO TURN90INT
               if (sensor_input[3]==1'b0) begin
                        timer<=50_000_000;
                        timer_t<=15_000_000;
                        state<=TURN90INT;
            end else begin
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                end
            end
            TURN90INT: begin // TURN 90 DEGREES AT THE INTERSECTION THAN CHANGE TO GFLTB
            if(timer_t>0)begin
                    timer_t<=timer_t-1;
                    motor_control[0] <= 0; // IN1
                    motor_control[1] <= 1; //IN2
                    motor_control[2] <= 1; //ENA
                    motor_control[3] <= 0; //IN3
                    motor_control[4] <= 1; //IN4
                    motor_control[5] <= 1; //ENB
            
               end else if(timer>0)begin
                    timer<=timer-1;
                    motor_control[0] <= 1; // IN1
                    motor_control[1] <= 0; //IN2
                    motor_control[2] <= 1; //ENA
                    motor_control[3] <= 0; //IN3
                    motor_control[4] <= 1; //IN4
                    motor_control[5] <= 1; //ENB
                end else if(sensor_input[2:0] == 3'b101)begin
                    state <= GFLTB;
                end
            end
            GFLTB: begin // FOLLOW LINE UNTILL BOX DETECTED THAN CHANGE TO DB1
                if(box_input==1'b0)begin
                state<=DB1;
                timer<=100_000_000;
                timer_t<=50_000_000;
            end else begin
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                end
            end
            
            DB1: begin // SERVO 1 LOWER DELAY SERVO 2 OPEN CHANGE TO DB2
                motor_control[0] <= 0; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 0; //ENA
                motor_control[3] <= 0; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 0; //ENB
                servo2_angle<=170;
                if(timer_t>0)begin
                timer_t<=timer_t-1;
                end else if(timer>0)begin
                    timer<=timer-1;
                    servo1_angle<=50;
                end else begin
                    servo2_angle<=90;
                    timer_s<=150_000_000;
                    state <= DB2;
                end
            end
            DB2: begin // DELAY SERVO 1 HIGH CHANGE TO DB3 
                motor_control[0] <= 0; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 0; //ENA
                motor_control[3] <= 0; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 0; //ENB
                if(timer_s>0)begin
                    timer_s<=timer_s-1;
                end else begin
                    servo1_angle<=150;
                    timer<=150_000_000;
                    state <= DB3;
                end
            end
            DB3: begin //DELAY SERVO2 OPEN OR CLOSED DEPENDING ON THE TESTS CHANGE STATE TO TURN180AB
                motor_control[0] <= 0; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 0; //ENA
                motor_control[3] <= 0; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 0; //ENB
                if(timer>0)begin
                    timer<=timer-1;
                end else begin
                    servo2_angle<=0;
                    servo1_angle<=0;
                    timer_s<=100_000_000;
                    timer_t<=100_000_000;
                    timer<=15_000_000;
                    state <= TURN180AB;
                end
            end
            TURN180AB: begin // 180 TURN CHANGE TO FLWLABD
                if(timer_t>0)begin
                    timer_t<=timer_t-1;
                end else if(timer>0)begin
                    timer<=timer-1;
                        motor_control[0] <= 0; // IN1
                        motor_control[1] <= 1; //IN2
                        motor_control[2] <= 1; //ENA
                        motor_control[3] <= 0; //IN3
                        motor_control[4] <= 1; //IN4
                        motor_control[5] <= 1; //ENB
                end else if(timer_s>0)begin
                        timer_s<=timer_s-1;
                        motor_control[0] <= 1; // IN1
                        motor_control[1] <= 0; //IN2
                        motor_control[2] <= 1; //ENA
                        motor_control[3] <= 0; //IN3
                        motor_control[4] <= 1; //IN4
                        motor_control[5] <= 1; //ENB
                    end else if(sensor_input[2:0] == 3'b110)begin
                        state <= FLWLABD;
                   // end else begin
                     //   state <= FLWLABD;
                        //motor_control[0] <= 1; // IN1
                        //motor_control[1] <= 0; //IN2
                        //motor_control[2] <= 1; //ENA
                        //motor_control[3] <= 0; //IN3
                        //motor_control[4] <= 1; //IN4
                        //motor_control[5] <= 1; //ENB
                end
            end
            FLWLABD: begin //FOLLOW LINE UNTILL 4TH SENSOR TRIGGERED CHANGE TO TURN90F
                if(sensor_input[3]==1'b0) begin
                timer<=50_000_000;
                timer_t<=15_000_000;
                state<=TURN90F;
                end else begin
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                end
            end
            TURN90F: begin // FINAL 90 DEGREE TURN THAN CHANGE TO FLWF
            if(timer_t>0)begin
            timer_t<=timer_t-1;
                    motor_control[0] <= 0; // IN1
                    motor_control[1] <= 1; //IN2
                    motor_control[2] <= 1; //ENA
                    motor_control[3] <= 0; //IN3
                    motor_control[4] <= 1; //IN4
                    motor_control[5] <= 1; //ENB
            end else if(timer>0)begin
                    timer<=timer-1;
                    motor_control[0] <= 1; // IN1
                    motor_control[1] <= 0; //IN2
                    motor_control[2] <= 1; //ENA
                    motor_control[3] <= 0; //IN3
                    motor_control[4] <= 1; //IN4
                    motor_control[5] <= 1; //ENB
                end else if(sensor_input[2:0] == 3'b101)begin
                    state <= FLWF;
                //end else begin
                    //motor_control[0] <= 1; // IN1
                    //motor_control[1] <= 0; //IN2
                    //motor_control[2] <= 1; //ENA
                    //motor_control[3] <= 0; //IN3
                    //motor_control[4] <= 1; //IN4
                    //motor_control[5] <= 1; //ENB
                end
            end
            FLWF: begin // FOLLOW LINE UNTILL RECIEVER DETECTED THAN CHANGE TO FINAL
                if(box_input==1'b0)begin
                state<=FINAL;
            end else begin
                motor_control[0] <= ~sensor_input[2] | sensor_input[0] | ~sensor_input[1]; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 1; //ENA
                motor_control[3] <= sensor_input[2] | ~sensor_input[0] | ~sensor_input[1]; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 1; //ENB
                end
            end
            FINAL: begin// ALL STOP EMIT THE SIGNAL
                motor_control[0] <= 0; // IN1
                motor_control[1] <= 0; //IN2
                motor_control[2] <= 0; //ENA
                motor_control[3] <= 0; //IN3
                motor_control[4] <= 0; //IN4
                motor_control[5] <= 0; //ENB
                select_freq<=freq;
            end
        endcase
    end
endmodule

