module DF_SYNC(
 input                                clk,  
 input                                rst,  
 input                 [3:0]          ASYN_ptr,               
 output reg            [3:0]          SYNC_ptr
 );
  reg   [3:0] D_FF;
  always @(posedge clk or negedge rst) begin
      if (!rst) begin
         D_FF     <= 'b0;  
         SYNC_ptr <= 'b0; 
      end
      else  begin
         D_FF     <= ASYN_ptr;
         SYNC_ptr <= D_FF; 
      end
  end
  


endmodule