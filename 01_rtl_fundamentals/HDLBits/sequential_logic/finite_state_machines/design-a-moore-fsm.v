// Q4. [10] A large reservoir of water serves several users. In order to keep the level of water sufficiently
// high, three sensors are placed vertically at 5-inch intervals. When the water level is above the highest
// sensor (S3), the input flow rate should be zero. When the level is below the lowest sensor (S1), the flow
// rate should be at maximum (both Nominal flow valve and Supplemental flow valve opened). The flow
// rate when the level is between the upper and lower sensors is determined by two factors: the water level
// and the level previous to the last sensor change. Each water level has a nominal flow rate associated with
// it, as shown in the table below. If the sensor change indicates that the previous level was lower than the
// current level, the nominal flow rate should take place. If the previous level was higher than the current
// level, the flow rate should be increased by opening the Supplemental flow valve (controlled by DFR).
// Draw the Moore model state diagram for the water reservoir controller. Clearly indicate all state
// transitions and outputs for each state. The inputs to your FSM are S1, S2 and S3; the outputs are FR1,
// FR2, FR3 and DFR.


// Water Level         Sensors Asserted    Nominal Flow Rate Inputs to Be Asserted
// Above S3            S1, S2, S3          None
// Between S3 and S2   S1, S2              FR1
// Between S2 and S1   S1                  FR1, FR2
// Below S1            None                FR1, FR2, FR3

// Debido a que es una FSM MOORE (salidas solo dependen del estado actual) para representar DFR la dirección del cambio
// Es necesario agregar 2 estados más 

module top_module (
    input clk,
    input reset,
    input [3:1] s,
    output fr3,
    output fr2,
    output fr1,
    output dfr
);

    // 6 estados para distinguir dirección de entrada en niveles intermedios
    localparam [2:0]
        BAJO       = 3'd0,
        MEDIO_SUBE = 3'd1,
        MEDIO_BAJA = 3'd2,
        ALTO_SUBE  = 3'd3,
        ALTO_BAJA  = 3'd4,
        LLENO      = 3'd5;

    // Patrones de sensores s[3:1]
    localparam [2:0]
        NONE   = 3'b000,
        S1     = 3'b001,
        S1S2   = 3'b011,
        S1S2S3 = 3'b111;

    reg [2:0] cur_state;
    reg [2:0] next_state;

    // 1. Lógica de próximo estado (combinacional)
    always @(*) begin
        next_state = cur_state;

        case (cur_state)
            BAJO: begin
                if (s == S1)
                    next_state = MEDIO_SUBE;
                else
                    next_state = BAJO;
            end

            MEDIO_SUBE: begin
                if (s == S1S2)
                    next_state = ALTO_SUBE;
                else if (s == NONE)
                    next_state = BAJO;
                else
                    next_state = MEDIO_SUBE;
            end

            MEDIO_BAJA: begin
                if (s == NONE)
                    next_state = BAJO;
                else if (s == S1S2)
                    next_state = ALTO_SUBE;
                else
                    next_state = MEDIO_BAJA;
            end

            ALTO_SUBE: begin
                if (s == S1S2S3)
                    next_state = LLENO;
                else if (s == S1)
                    next_state = MEDIO_BAJA;
                else
                    next_state = ALTO_SUBE;
            end

            ALTO_BAJA: begin
                if (s == S1)
                    next_state = MEDIO_BAJA;
                else if (s == S1S2S3)
                    next_state = LLENO;
                else
                    next_state = ALTO_BAJA;
            end

            LLENO: begin
                if (s == S1S2)
                    next_state = ALTO_BAJA;
                else
                    next_state = LLENO;
            end

            default: next_state = BAJO;
        endcase
    end

    // 2. Registro de estado síncrono
    always @(posedge clk) begin
        if (reset)
            cur_state <= BAJO;
        else
            cur_state <= next_state;
    end

    // 3. Salidas Moore puras (dependen únicamente de cur_state)
    always @(*) begin
        fr3 = 1'b0;
        fr2 = 1'b0;
        fr1 = 1'b0;
        dfr = 1'b0;

        case (cur_state)
            BAJO: begin
                fr3 = 1'b1;
                fr2 = 1'b1;
                fr1 = 1'b1;
                dfr = 1'b1;
            end

            MEDIO_SUBE: begin
                fr3 = 1'b0;
                fr2 = 1'b1;
                fr1 = 1'b1;
                dfr = 1'b0;
            end

            MEDIO_BAJA: begin
                fr3 = 1'b0;
                fr2 = 1'b1;
                fr1 = 1'b1;
                dfr = 1'b1;
            end

            ALTO_SUBE: begin
                fr3 = 1'b0;
                fr2 = 1'b0;
                fr1 = 1'b1;
                dfr = 1'b0;
            end

            ALTO_BAJA: begin
                fr3 = 1'b0;
                fr2 = 1'b0;
                fr1 = 1'b1;
                dfr = 1'b1;
            end

            LLENO: begin
                fr3 = 1'b0;
                fr2 = 1'b0;
                fr1 = 1'b0;
                dfr = 1'b0;
            end

            default: begin
                fr3 = 1'b1;
                fr2 = 1'b1;
                fr1 = 1'b1;
                dfr = 1'b1;
            end
        endcase
    end

endmodule


// //HDLbits solution
// module top_module (
// 	input clk,
// 	input reset,
// 	input [3:1] s,
// 	output reg fr3,
// 	output reg fr2,
// 	output reg fr1,
// 	output reg dfr
// );


// 	// Give state names and assignments. I'm lazy, so I like to use decimal numbers.
// 	// It doesn't really matter what assignment is used, as long as they're unique.
// 	// We have 6 states here.
// 	parameter A2=0, B1=1, B2=2, C1=3, C2=4, D1=5;
// 	reg [2:0] state, next;		// Make sure these are big enough to hold the state encodings.
	


//     // Edge-triggered always block (DFFs) for state flip-flops. Synchronous reset.	
// 	always @(posedge clk) begin
// 		if (reset) state <= A2;
// 		else state <= next;
// 	end



//     // Combinational always block for state transition logic. Given the current state and inputs,
//     // what should be next state be?
//     // Combinational always block: Use blocking assignments.    
// 	always@(*) begin
// 		case (state)
// 			A2: next = s[1] ? B1 : A2;
// 			B1: next = s[2] ? C1 : (s[1] ? B1 : A2);
// 			B2: next = s[2] ? C1 : (s[1] ? B2 : A2);
// 			C1: next = s[3] ? D1 : (s[2] ? C1 : B2);
// 			C2: next = s[3] ? D1 : (s[2] ? C2 : B2);
// 			D1: next = s[3] ? D1 : C2;
// 			default: next = 'x;
// 		endcase
// 	end
	
	
	
// 	// Combinational output logic. In this problem, a procedural block (combinational always block) 
// 	// is more convenient. Be careful not to create a latch.
// 	always@(*) begin
// 		case (state)
// 			A2: {fr3, fr2, fr1, dfr} = 4'b1111;
// 			B1: {fr3, fr2, fr1, dfr} = 4'b0110;
// 			B2: {fr3, fr2, fr1, dfr} = 4'b0111;
// 			C1: {fr3, fr2, fr1, dfr} = 4'b0010;
// 			C2: {fr3, fr2, fr1, dfr} = 4'b0011;
// 			D1: {fr3, fr2, fr1, dfr} = 4'b0000;
// 			default: {fr3, fr2, fr1, dfr} = 'x;
// 		endcase
// 	end
	
// endmodule
