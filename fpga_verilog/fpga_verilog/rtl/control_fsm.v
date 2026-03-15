// =============================================================================
// control_fsm.v
// Motor controller FSM: IDLE → RUN → BRAKE → FAULT
// KEY[0] = start, KEY[1] = brake, SW[9] = inject fault
// =============================================================================

module control_fsm (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       key_start,     // active-low, KEY[0]
    input  wire       key_brake,     // active-low, KEY[1]
    input  wire       fault_in,      // SW[9]
    input  wire [7:0] sw_duty,       // SW[7:0] — desired duty cycle
    output reg  [7:0] duty_cycle,    // to PWM generator
    output reg  [3:0] state_leds,    // LEDR[3:0] — state indicator
    output reg        motor_enable
);

    // State encoding
    localparam IDLE  = 2'd0,
               RUN   = 2'd1,
               BRAKE = 2'd2,
               FAULT = 2'd3;

    reg [1:0] state, next_state;

    // State register
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) state <= IDLE;
        else        state <= next_state;
    end

    // Next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            IDLE:  if (!key_start && !fault_in)  next_state = RUN;
                   else if (fault_in)             next_state = FAULT;
            RUN:   if (!key_brake)                next_state = BRAKE;
                   else if (fault_in)             next_state = FAULT;
            BRAKE: if (state == BRAKE)            next_state = IDLE;  // single-cycle brake
            FAULT: if (!key_start && !key_brake)  next_state = IDLE;  // manual reset
        endcase
    end

    // Output logic
    always @(*) begin
        duty_cycle   = 8'd0;
        state_leds   = 4'b0000;
        motor_enable = 1'b0;
        case (state)
            IDLE:  begin state_leds = 4'b0001; end
            RUN:   begin duty_cycle = sw_duty; state_leds = 4'b0010; motor_enable = 1'b1; end
            BRAKE: begin duty_cycle = 8'd0;    state_leds = 4'b0100; motor_enable = 1'b0; end
            FAULT: begin state_leds = 4'b1000; end
        endcase
    end

endmodule
