module controller import calculator_pkg::*;(
  	input  logic              clk_i,
    input  logic              rst_i,
  
  	// Memory Access
    input  logic [ADDR_W-1:0] read_start_addr,
    input  logic [ADDR_W-1:0] read_end_addr,
    input  logic [ADDR_W-1:0] write_start_addr,
    input  logic [ADDR_W-1:0] write_end_addr,
  
  	// Control
    output logic write,
    output logic [ADDR_W-1:0] w_addr,
    output logic [MEM_WORD_SIZE-1:0] w_data,

    output logic read,
    output logic [ADDR_W-1:0] r_addr,
    input  logic [MEM_WORD_SIZE-1:0] r_data,

  	// Buffer Control (1 = upper, 0, = lower)
    output logic              buffer_control,
  
  	// These go into adder
  	output logic [DATA_W-1:0]       op_a,
    output logic [DATA_W-1:0]       op_b,
  
    input  logic [MEM_WORD_SIZE-1:0]       buff_result
  
); 
	//TODO: Write your controller state machine as you see fit. 
	//HINT: See "6.2 Two Always BLock FSM coding style" from refmaterials/1_fsm_in_systemVerilog.pdf
	// This serves as a good starting point, but you might find it more intuitive to add more than two always blocks.

  	state_t state, next;

    // Pointers and counters
    logic [ADDR_W-1:0] read_pointer, write_pointer;
    logic        read_count; // 0: lower, 1: upper

    always_ff @(posedge clk_i) begin
        if (rst_i) begin
            state     <= S_IDLE;
            read_pointer  <= read_start_addr;
            write_pointer <= write_start_addr;
            read_count <= 0;
        end else begin
            state <= next;
            // Update pointers based on current state, not next state
            if (state == S_WRITE) begin
                // After writing, move to next locations
                read_pointer <= read_pointer + 2;  // Move to next pair of numbers
                write_pointer <= write_pointer + 1; // Move to next write location
                read_count <= 0;
            end else if (state == S_ADD) begin
                read_count <= read_count + 1;  // Toggle between lower/upper
            end
        end
    end

    always_comb begin
        // Default assignments
        next = state;
        write = 0;
        read = 0;
        buffer_control = read_count;
        r_addr = read_pointer + read_count;
        w_addr = write_pointer;
        w_data = buff_result;
        op_a = '0;  // Default to zero
        op_b = '0;  // Default to zero

        case (state)

            S_IDLE: begin
                write = 0;
                read = 0;
                buffer_control = 0;
                next=S_READ;
            end

            S_READ: begin
                read = 1; //controller asserts the read signal, transitions from IDLE 
                next = S_ADD;
            end

			S_ADD: begin
                op_a = r_data[31:0];
                op_b = r_data[63:32]; 
                buffer_control = read_count; // 0: lower, 1: upper
                if (buffer_control == 0)
                    next = S_READ; // read upper half next
                else
                    next = S_WRITE; // buffer full, write next
            end

            S_WRITE: begin
                write = 1;
                w_addr = write_pointer;
                w_data = buff_result;

                if (write_pointer == write_end_addr || read_pointer >= read_end_addr-1)
                    next = S_END;
                else 
                    next = S_READ;

            end

            S_END: begin
                next = S_END;
            end
        endcase
    end

endmodule