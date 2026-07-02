module even_odd_merge_sorter(
  input logic [7:0] A,
  input logic [7:0] B,
  input logic [7:0] C,
  input logic [7:0] D,
  output logic [7:0] max,
  output logic [7:0] second_max,
  output logic [7:0] second_min,
  output logic [7:0] min,
  input logic clk,
  input logic rst
);

logic [7:0] sorter_1_max, sorter_1_min;
logic [7:0] sorter_2_max, sorter_2_min;
logic [7:0] sorter_3_max, sorter_3_min;
logic [7:0] sorter_4_max, sorter_4_min;

logic [7:0] reg1_s1_max, reg1_s1_min, reg1_s2_max, reg1_s2_min;
logic [7:0] reg2_s3_max, reg2_s3_min, reg2_s4_max, reg2_s4_min;

sorter sorter_1 (A, B, sorter_1_max, sorter_1_min);
sorter sorter_2 (C, D, sorter_2_max, sorter_2_min);

sorter sorter_3 (reg1_s1_max, reg1_s2_max, sorter_3_max, sorter_3_min);
sorter sorter_4 (reg1_s1_min, reg1_s2_min, sorter_4_max, sorter_4_min);

sorter sorter_5 (reg2_s3_min, reg2_s4_max, second_max, second_min);

always_ff @(posedge clk) begin
    if (rst) begin
        reg1_s1_max <= 0; reg1_s1_min <= 0; reg1_s2_max <= 0; reg1_s2_min <= 0;
        reg2_s3_max <= 0; reg2_s3_min <= 0; reg2_s4_max <= 0; reg2_s4_min <= 0;
    end else begin
        reg1_s1_max <= sorter_1_max;
        reg1_s1_min <= sorter_1_min;
        reg1_s2_max <= sorter_2_max;
        reg1_s2_min <= sorter_2_min;

        reg2_s3_max <= sorter_3_max;
        reg2_s3_min <= sorter_3_min;
        reg2_s4_max <= sorter_4_max;
        reg2_s4_min <= sorter_4_min;
    end
end

assign max = reg2_s3_max;
assign min = reg2_s4_min;

endmodule