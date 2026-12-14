// ECE260A Lab 3 -- design G: carry-save adder (2 rows of 3:2 CSA) + Brent-Kung final adder
// Same CSA rows as designs D/E. The final 17-bit adder is a Brent-Kung prefix adder:
// fewer prefix cells than Kogge-Stone (less area/power), ~2*log2(N) levels instead of log2(N).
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
  localparam L = $clog2(N);           // 5 for N=17

  logic         [w-1:0] s1;           // CSA row 1 sum
  logic         [w  :0] c1;           // CSA row 1 carry, c1[0]=0
  logic         [w  :0] s2;           // CSA row 2 sum
  logic         [w+1:0] c2;           // CSA row 2 carry, c2[0]=0
  logic         [N-1:0] g, pg;        // prefix generate / propagate (updated in place)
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

    // Brent-Kung: bitwise generate / propagate of s2 + c2[w:0]
    for(int i=0; i<N; i++) begin
      g[i]  = s2[i] & c2[i];
      pg[i] = s2[i] ^ c2[i];
    end
    p = pg;
    // up-sweep: combine at bits 1,3,5..; 3,7,11..; 7,15..; 15..
    for(int k=0; k<L; k++)
      for(int i=(2<<k)-1; i<N; i+=(2<<k)) begin
        g[i]  = g[i] | (pg[i] & g[i-(1<<k)]);
        pg[i] = pg[i] & pg[i-(1<<k)];
      end
    // down-sweep: fill in the remaining bits (11; 5,9,13; 2,4,6..16)
    for(int k=L-2; k>=0; k--)
      for(int i=3*(1<<k)-1; i<N; i+=(2<<k)) begin
        g[i]  = g[i] | (pg[i] & g[i-(1<<k)]);
        pg[i] = pg[i] & pg[i-(1<<k)];
      end
    // g[i] = carry out of bit i (carry-in is 0)
    sum[0] = p[0];
    for(int i=1; i<N; i++)
      sum[i] = p[i] ^ g[i-1];
    sum[w+1] = g[N-1];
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
