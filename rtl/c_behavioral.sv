// ECE260A Lab 3 -- design C: behavioral 4-operand add
// Adder block is a single "+" expression: Design Compiler / DesignWare chooses the architecture.
// Ports, registers and module name are identical to the reference (fir4rca_u).
module fir4rca_u #(parameter w=16)(
  input                      clk,
                             reset,
  input         [w-1:0] a,
  output logic  [w+1:0] s);
// delay pipeline for input a
  logic         [w-1:0] ar, br, cr, dr;

// ADDER LOGIC (only part that differs from the reference)
  logic         [w+1:0] sum;

  always_comb
    sum = ar + br + cr + dr;          // operands are zero-extended to the 18-bit width of sum
// END OF ADDER LOGIC

// sequential logic -- standardized for everyone (unchanged from reference)
  always_ff @(posedge clk)
    if(reset) begin
	  ar <= 'b0;
	  br <= 'b0;
	  cr <= 'b0;
	  dr <= 'b0;
	  s  <= 'b0;
    end
    else begin
	  ar <= a;
	  br <= ar;
	  cr <= br;
	  dr <= cr;
	  s  <= sum;
	end

endmodule
