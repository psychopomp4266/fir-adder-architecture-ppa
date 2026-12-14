// ECE260A Lab 3 -- design E: carry-save adder (2 rows of 3:2 CSA) + Kogge-Stone final adder
// Same CSA rows as design D; the final 17-bit carry-propagate adder is a Kogge-Stone
// parallel-prefix adder: carries in log2(17) -> 5 levels instead of a 17-bit ripple.
// Ports, registers and module name are identical to the reference (fir4rca_u).
module fir4rca_u #(parameter w=16)(
  input                      clk,
                             reset,
  input         [w-1:0] a,
  output logic  [w+1:0] s);
// delay pipeline for input a
  logic         [w-1:0] ar, br, cr, dr;

// ADDER LOGIC (only part that differs from the reference)
  localparam N = w+1;                 // final adder width (bits 0..w)
  localparam L = $clog2(N);           // prefix levels (5 for N=17)

  logic         [w-1:0] s1;           // CSA row 1 sum
  logic         [w  :0] c1;           // CSA row 1 carry, c1[0]=0
  logic         [w  :0] s2;           // CSA row 2 sum
  logic         [w+1:0] c2;           // CSA row 2 carry, c2[0]=0
  logic         [N-1:0] G [0:L];      // group generate,  level 0..L
  logic         [N-1:0] P [0:L];      // group propagate, level 0..L
  logic         [N-1:0] p;            // bit propagate (for sum bits)
  logic         [w+1:0] sum;

  always_comb begin
    // CSA row 1
    c1[0] = 1'b0;
    for(int i=0; i<w; i++)
      {c1[i+1],s1[i]} = ar[i] + br[i] + cr[i];
    // CSA row 2
    c2[0] = 1'b0;
    for(int i=0; i<w; i++)
      {c2[i+1],s2[i]} = s1[i] + c1[i] + dr[i];
    s2[w]   = c1[w];
    c2[w+1] = 1'b0;

    // Kogge-Stone: level 0 = bitwise generate / propagate of s2 + c2[w:0]
    for(int i=0; i<N; i++) begin
      G[0][i] = s2[i] & c2[i];
      P[0][i] = s2[i] ^ c2[i];
    end
    p = P[0];
    // level k combines bit i with bit i-2^(k-1)
    for(int k=1; k<=L; k++)
      for(int i=0; i<N; i++)
        if (i >= (1<<(k-1))) begin
          G[k][i] = G[k-1][i] | (P[k-1][i] & G[k-1][i-(1<<(k-1))]);
          P[k][i] = P[k-1][i] &  P[k-1][i-(1<<(k-1))];
        end
        else begin
          G[k][i] = G[k-1][i];
          P[k][i] = P[k-1][i];
        end
    // G[L][i] = carry out of bit i (carry-in is 0)
    sum[0] = p[0];
    for(int i=1; i<N; i++)
      sum[i] = p[i] ^ G[L][i-1];
    sum[w+1] = G[L][N-1];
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
