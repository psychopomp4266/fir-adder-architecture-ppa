// ECE260A Lab 3 -- design F: 4:2 compressor row + Kogge-Stone final adder
// One row of 4:2 compressors reduces ar,br,cr,dr to two vectors (S, C) in ~3 XOR delays
// (two 3:2 CSA rows, as in D/E, take ~4 XOR delays). The horizontal carry (cout) of each
// compressor does NOT depend on its cin, so there is no ripple inside the row.
// Final 17-bit adder: Kogge-Stone, same as design E.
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

  logic         [w-1:0] x12, x34, d;  // compressor internal XORs
  logic         [w  :0] ci;           // horizontal carry into bit i, ci[0]=0
  logic         [w  :0] S;            // compressor sum vector    (weight 2^i)
  logic         [w  :0] C;            // compressor carry vector  (weight 2^i), C[0]=0
  logic         [N-1:0] G [0:L];      // group generate,  level 0..L
  logic         [N-1:0] P [0:L];      // group propagate, level 0..L
  logic         [N-1:0] p;            // bit propagate (for sum bits)
  logic         [w+1:0] sum;

  always_comb begin
    // 4:2 compressor row: ar[i]+br[i]+cr[i]+dr[i]+ci[i] = S[i] + 2*(C[i+1] + ci[i+1])
    ci[0] = 1'b0;
    C[0]  = 1'b0;
    for(int i=0; i<w; i++) begin
      x12[i]  = ar[i] ^ br[i];
      x34[i]  = cr[i] ^ dr[i];
      d[i]    = x12[i] ^ x34[i];
      ci[i+1] = x12[i] ? cr[i] : ar[i];   // cout: majority(ar,br,cr), independent of ci
      S[i]    = d[i] ^ ci[i];
      C[i+1]  = d[i] ? ci[i] : dr[i];     // carry: majority(ar^br^cr, dr, ci)
    end
    S[w] = ci[w];                          // top bit: only the last horizontal carry

    // Kogge-Stone final adder on S + C
    for(int i=0; i<N; i++) begin
      G[0][i] = S[i] & C[i];
      P[0][i] = S[i] ^ C[i];
    end
    p = P[0];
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
