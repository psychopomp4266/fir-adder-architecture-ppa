// ECE260A Lab 3 -- design D: carry-save adder (2 rows of 3:2 CSA) + ripple-carry final adder
// Based on W&H Fig. 11.42(c) / reference/assignment itself/fir4c_fig11_42_u.sv,
// but the final adder is written as an explicit ripple chain (not a behavioral "+").
// Ports, registers and module name are identical to the reference (fir4rca_u).
module fir4rca_u #(parameter w=16)(
  input                      clk,
                             reset,
  input         [w-1:0] a,
  output logic  [w+1:0] s);
// delay pipeline for input a
  logic         [w-1:0] ar, br, cr, dr;

// ADDER LOGIC (only part that differs from the reference)
  logic         [w-1:0] s1;           // CSA row 1 sum      (ar+br+cr)
  logic         [w  :0] c1;           // CSA row 1 carry, c1[0]=0
  logic         [w  :0] s2;           // CSA row 2 sum      (s1+c1+dr)
  logic         [w+1:0] c2;           // CSA row 2 carry, c2[0]=0
  logic         [w+1:0] rc;           // ripple carries of final adder
  logic         [w+1:0] sum;

  always_comb begin
    // CSA row 1: full adders, no carry propagation
    c1[0] = 1'b0;
    for(int i=0; i<w; i++)
      {c1[i+1],s1[i]} = ar[i] + br[i] + cr[i];
    // CSA row 2: add dr; top bit only has c1[w]
    c2[0] = 1'b0;
    for(int i=0; i<w; i++)
      {c2[i+1],s2[i]} = s1[i] + c1[i] + dr[i];
    s2[w]   = c1[w];
    c2[w+1] = 1'b0;
    // final carry-propagate adder: ripple carry over bits 0..w, sum = s2 + c2
    rc[0] = 1'b0;
    for(int i=0; i<=w; i++)
      {rc[i+1],sum[i]} = s2[i] + c2[i] + rc[i];
    sum[w+1] = rc[w+1];
  end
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
