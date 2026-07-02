module hamming_tb;

localparam EXAMPLES = 10;

int error_cnt;

logic clk, rst;
logic[4:0] inp, out;

logic [14:0] ex_inp  [EXAMPLES-1:0];
logic [19:0] ref_out [EXAMPLES-1:0];


logic [14:0] inp_stream;
logic [19:0] out_stream;


hamming_core DUT(
  .clk (clk),
  .rst (rst),
  .inp (inp),
  .out (out)
);

always begin
  clk = 1'b1;
  #10ns;
  clk = 1'b0;
  #10ns;
end

initial begin  
  $display("~~~ Starting the simulation! ~~~"); 
  INITIALIZE();
  
  for (int ex=0; ex<EXAMPLES; ex++) begin
    RUN_EXAMPLE(ex);
    repeat(20) @(posedge clk);
  end
  
  $display("\n%2d/%2d Passed!", EXAMPLES-error_cnt, EXAMPLES);
  $display("~~~ End of simulation! ~~~"); 
  $stop();
end


// Task to initialize the test vectors
task INITIALIZE();
    error_cnt = 0;

    for (int i = 0; i < EXAMPLES; ++i) begin
        ex_inp[i]  = $urandom;
        ref_out[i] = {
            ex_inp[i][11]^ex_inp[i][12]^ex_inp[i][13]^ex_inp[i][14],
            ex_inp[i][4] ^ex_inp[i][5] ^ex_inp[i][6] ^ex_inp[i][7]^ex_inp[i][8]^ex_inp[i][9]^ex_inp[i][10],
            ex_inp[i][1] ^ex_inp[i][2] ^ex_inp[i][3] ^ex_inp[i][7]^ex_inp[i][8]^ex_inp[i][9]^ex_inp[i][10]^ex_inp[i][14],
            ex_inp[i][0] ^ex_inp[i][2] ^ex_inp[i][3] ^ex_inp[i][5]^ex_inp[i][6]^ex_inp[i][9]^ex_inp[i][10]^ex_inp[i][12]^ex_inp[i][13],
            ex_inp[i][0] ^ex_inp[i][1] ^ex_inp[i][3] ^ex_inp[i][4]^ex_inp[i][6]^ex_inp[i][8]^ex_inp[i][10]^ex_inp[i][11]^ex_inp[i][13],
            ex_inp[i]
        };

    end
    // ex_inp[0]      = 11'b01010010011;
    // ref_out[0] = 15'b110101010010011;
	
	// ex_inp[1]      = 11'b10011110101;
    // ref_out[1] = 15'b111010011110101;
	
	// ex_inp[2]      = 11'b10110001010;
    // ref_out[2] = 15'b110010110001010;
	
	// ex_inp[3]      = 11'b10101010101;
    // ref_out[3] = 15'b010110101010101;
	
	// ex_inp[4]      = 11'b00000000110;
    // ref_out[4] = 15'b001100000000110;
	
	// ex_inp[5]      = 11'b11111111100;
    // ref_out[5] = 15'b100111111111100;
	
	// ex_inp[6]      = 11'b00000000011;
    // ref_out[6] = 15'b011000000000011;
	
	// ex_inp[7]      = 11'b00011100011;
    // ref_out[7] = 15'b101100011100011;
	
	// ex_inp[8]      = 11'b11110000000;
    // ref_out[8] = 15'b000011110000000;
	
	// ex_inp[9]      = 11'b00000001111;
    // ref_out[9] = 15'b011100000001111;
endtask


// RESET task to start an operation
task RESET(logic [14:0] is);
  rst <= 1'b1;
  out_stream <= 15'b0;
  inp_stream <= is;
  repeat(5) @(posedge clk);
  rst <= 1'b0;
endtask


// Input Stream task to send data to design
task SEND_BITS(int indx);
  inp <= inp_stream[indx +: 5];
  @(posedge clk);
endtask


// Reading the output data
task READ_BITS();
  out_stream[14:0] <= out_stream[19:5];
  out_stream[19:15] <= out;
  @(posedge clk);
endtask


// Example run Task
task RUN_EXAMPLE(int ID);
  $display("Running example No.%1d", ID);
  RESET(ex_inp[ID]);
  
  // start sending message  
  for (int i=0; i<15; i+=5)
    SEND_BITS(i);
  
  @(posedge clk);  // wait one cycle
  
  // start reading output
  for (int i=0; i<100; i++)
  begin
    READ_BITS();
	if (out_stream[14:0] == inp_stream)
	  break;
  end
  
  if (ref_out[ID] !== out_stream)
  begin
    $display("  Validation failed!");
	$display("  Received: %b, while expecting %b", out_stream, ref_out[ID]);
	error_cnt++;
  end
  else
  begin
    $display("  Output Stream: {%b}%b   -> Pass!!!", out_stream[19:15], out_stream[14:0]);
  end
  
endtask

endmodule
