module ALU#(parameter IN_WIDTH = 8,
            parameter OUT_WIDTH = 16)
(
input     wire                        clk,
input     wire                        rst,
input     wire                        enable,           
input     wire   [IN_WIDTH-1:0]        A,
input     wire   [IN_WIDTH-1:0]        B,  
input     wire   [3:0]                ALU_FUN,
output    reg                         OUT_valid,          
output    reg    [OUT_WIDTH-1:0]       ALU_OUT
 ) ;

reg  [OUT_WIDTH-1:0] out;
reg                 out_valid;

always @(posedge clk or negedge rst) begin
  if (!rst) begin
    ALU_OUT <= 'b0;
    OUT_valid <= 1'b0;
  end
  else  begin
    ALU_OUT <= out;
    OUT_valid <= out_valid;
  end
end


always @(*) begin   
   out_valid = 1'b0;
   out       = 'b0;
   if (enable) begin
     out_valid = 1'b1;
     case (ALU_FUN) 
      4'b0000: begin
                out = A+B; 
            end
      4'b0001: begin
                out = A-B; 

            end    
      4'b0010: begin
               out = A*B;   

            end
      4'b0011: begin
              out = A/B;  
            end
      4'b0100: begin
              out = A&B;  
            end
      4'b0101: begin
              out = A|B; 
            end
      4'b0110: begin
              out = ~(A+B); 
            end
      4'b0111: begin
              out = ~(A|B); 
            end
      4'b1000: begin
              out = A^B; 
            end
      4'b1001: begin
              out = A~^B; 
            end
      4'b1010: begin
              if (A==B) 
              begin
               out = 1;
              end
              else begin
               out = 0;   
              end
            
            end
      4'b1011: begin
              if (A>B) 
              begin
               out = 2;
              end
              else begin
               out = 0;  
              end 
            
            end
      4'b1100: begin
              if (A<B) 
              begin
               out = 3;
              end
              else begin
               out = 0;  
              end 
            
            end
      4'b1101: begin
              out = A >> 1; 
              
            end
      4'b1110: begin
              out = A << 1 ; 
            end                                  
      default: begin
                out = 'b0;
              end
     endcase
    end
  else begin
    out_valid = 1'b0;
  end
end



endmodule
