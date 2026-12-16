// The following is the state transition table for a Moore state machine with one input, one output, and four states. Implement this state machine. Include an asynchronous reset that resets the FSM to state A.

// State	Next state	   Output
//         in=0	in=1
// A	     A	     B	    0
// B	     C	     B	    0
// C	     A	     D	    0
// D	     C	     B	    1
module top_module(
    input clk,
    input in,
    input areset,
    output out); //

    parameter A=2'b00, B=2'b01, C=2'b10, D=2'b11;

    reg [1:0] cur_state;     // Output of the state register
    reg [1:0] next_state;    // Output of the next-state logic
    // State transition logic
    always @(posedge clk or posedge areset) begin
        if(areset) begin
            cur_state <= A;
        end else begin
            cur_state <= next_state;
        end
    end
    // State flip-flops with asynchronous reset
    always@(*) begin
        next_state = cur_state;
        case(cur_state)
            A: next_state = (in)? B:A;
            B: next_state = (in)? B:C;
            C: next_state = (in)? D:A;
            D: next_state = (in)? B:C;
            default: next_state = A;
        endcase
    end
    // Output logic
    assign out = (cur_state == D);

endmodule