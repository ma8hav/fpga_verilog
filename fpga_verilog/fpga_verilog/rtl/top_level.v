// =============================================================================
// top_level.v
// Top-level integration for DE1-SoC motor controller
// =============================================================================

module top_level (
    input  wire        CLOCK_50,
    input  wire [9:0]  SW,
    input  wire [1:0]  KEY,       // active-low pushbuttons
    output wire [9:0]  LEDR,
    output wire [6:0]  HEX0,
    output wire [6:0]  HEX1,
    output wire        GPIO_0_D0  // PWM output pin
);

    wire        rst_n      = SW[0];
    wire [7:0]  duty_cycle;
    wire [3:0]  state_leds;
    wire        motor_enable;
    wire        pwm_signal;

    control_fsm fsm (
        .clk         (CLOCK_50),
        .rst_n       (rst_n),
        .key_start   (KEY[0]),
        .key_brake   (KEY[1]),
        .fault_in    (SW[9]),
        .sw_duty     (SW[8:1]),
        .duty_cycle  (duty_cycle),
        .state_leds  (state_leds),
        .motor_enable(motor_enable)
    );

    pwm_generator pwm (
        .clk        (CLOCK_50),
        .rst_n      (rst_n),
        .duty_cycle (duty_cycle),
        .pwm_out    (pwm_signal)
    );

    hex_decoder hex0 (.bin(duty_cycle[3:0]), .seg(HEX0));
    hex_decoder hex1 (.bin(duty_cycle[7:4]), .seg(HEX1));

    assign LEDR[3:0] = state_leds;
    assign LEDR[9:4] = 6'b0;
    assign GPIO_0_D0 = motor_enable ? pwm_signal : 1'b0;

endmodule
