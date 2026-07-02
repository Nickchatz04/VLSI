module hamming_core(
  input  logic clk,
  input  logic rst,
  
  input  logic[4:0] inp,
  output logic[4:0] out
);

logic [14:0] bits;
logic [2:0]  counter;

always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        counter <= 0;
        bits    <= 0;
        out     <= 0;
    end else begin
        case (counter)
            0: begin bits[4:0] <= inp;
                counter <= 1;
                out <= 0;
                end
            1: begin bits[9:5] <= inp;
                counter <= 2;
                end
            2: begin bits[14:10] <= inp;
                counter <= 3;
                end
            3: begin out <= bits[4:0];
                counter <= 4;
                end
            4: begin out <= bits[9:5];
                counter <= 5;
                end
            5: begin out <= bits[14:10];
                counter <= 6;
                end
            6: begin
                out[0] <= bits[0]^bits[1]^bits[3]^bits[4]^bits[6]^bits[8]^bits[10]^bits[11]^bits[13];
                out[1] <= bits[0]^bits[2]^bits[3]^bits[5]^bits[6]^bits[9]^bits[10]^bits[12]^bits[13];
                out[2] <= bits[1]^bits[2]^bits[3]^bits[7]^bits[8]^bits[9]^bits[10]^bits[14];
                out[3] <= bits[4]^bits[5]^bits[6]^bits[7]^bits[8]^bits[9]^bits[10];
                out[4] <= bits[11]^bits[12]^bits[13]^bits[14];
                counter <= 7;
            end
            7: out <= 0;
        endcase
    end
end

endmodule