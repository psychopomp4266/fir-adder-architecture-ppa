// testbench for 4-tap, w-bit, unsigned averaging FIR filter
// ECE260A Lab 3 assignment   2025
// change parameter w to experiment wih wider operand vectors, such as 16 bits
module project_tb2_u;
  parameter           w     = 16;
  logic               clk   = 'b0,			          
                      reset = 'b1;	  // active high
  logic  [w-1:0] a; 	              // unsigned operands
  wire   [w+1:0] s;                   // sum output from DUT
  wire signed[w+2:0] dif1;   	      // diff. between theoretical and actual rums
  logic	 [w+1:0] s_b1;    	          // "golden" sum output
  logic  [w-1:0] ar, 				  // delays of input a -- parallels actual pipeline
                 br,				  //   in DUT
                 cr,
                 dr;	              // operand tapped delay line in testbench	

// device under test goes here
// choose "tree," "cascade," "CSA," or other topology
  fir4rca_u #(.w(w)) f1(.*);
//  fir4c_fig11_42 #(.w(w)) f1(.*);

  always begin			           	  // tick ... tock 
    #5ns clk = 'b1;
	#5ns clk = 'b0;
  end

// [local copy] added: error counter, corner-case vectors, PASS/FAIL summary
  int errors = 0;

  task automatic apply(input logic [w-1:0] val);
    a = val;
    #8ns $displayh(a,,,,,s,,,,s_b1,,,,dif1);
    if (dif1 !== 0) begin
      errors++;
      $display("  ** MISMATCH at %0t: s=%h expected=%h", $time, s, s_b1);
    end
    #2ns;
  endtask

  initial begin
    $display("a   s  s_b  diff");
    #10ns reset = '0;
    // corner cases: max values exercise the carries into s[17:16]
    repeat (6) apply('1);            // 0xFFFF -> sum 0x3FFFC
    repeat (5) apply('0);
    repeat (4) apply(16'hAAAA);
    repeat (4) apply(16'h5555);
    apply(16'h0001); apply(16'hFFFF); apply(16'h0001); apply(16'hFFFF);
    // original test: random operands (increased from 25 to 200)
	for(int i = 0; i < 200; i++)
	  apply($random);
    if (errors == 0) $display("*** TEST PASSED: 0 mismatches ***");
    else             $display("*** TEST FAILED: %0d mismatches ***", errors);
    #50ns $stop;
  end

  always @(posedge clk) 
    if(reset) begin :rst
	  ar  <= 'b0;
	  br  <= 'b0;
	  cr  <= 'b0;
	  dr  <= 'b0;
	  s_b1<= 'b0;
	end  :rst
	else begin :run
      ar  <= a;						  // match DUT's input pipe reg. delay
      br  <= ar;
      cr  <= br;
      dr  <= cr;
      s_b1 <= ar+br+cr+dr;			 // purely behavioral description of function
    end :run

  assign dif1 = s - s_b1;
endmodule


