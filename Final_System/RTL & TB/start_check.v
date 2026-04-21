module strt_check (
 input                            clk,  
 input                            rst, 
 input                            strt_chk_en, 
 input                            sampled_bit,
 input             [5:0]          edge_cnt,
 input             [5:0]          prescale,
 output reg                       strt_glitch
 );

  wire [4:0]      half;
  assign half = prescale >> 1 ;

 always @(posedge clk or negedge rst) begin
     if (!rst) begin
         strt_glitch <= 1'b0;
     end
     else if (strt_chk_en  && (edge_cnt == half + 2)) begin
            strt_glitch <= sampled_bit;
        end

 end
endmodule