module serializer #(parameter Data_wd = 8)
(
 input                            clk,  
 input                            rst, 
 input                            ser_en,
 input                            data_valid,
 input                            busy,
 input          [Data_wd-1:0]      P_DATA,                   
 output reg                       ser_data,
 output reg                       ser_done
 );

 reg [Data_wd-1:0] data ;
 reg [2:0] counter;
           
always @(posedge clk or negedge rst) begin
	if (!rst) begin
	    data     <= 8'b0;
		ser_data <= 0;
		ser_done <= 0;
		counter <= 3'b0 ;
	end
     else if(data_valid && !busy) begin
    	     data <= P_DATA;
          ser_data <= 0;
          ser_done <= 0;
          counter <= 3'b0 ;
     end
	else begin
       case(ser_en)
       1'b1 : begin
       	        ser_data <= data[0];
       	        data[6:0] <= data[7:1];
			   data[7] <= 1'b0;
               if (counter!=7) begin
			   counter <= counter +1;
       	      end
       	      else begin
       	       ser_done <= 1'b1;
       	      end
             end
        1'b0 : begin
       	      counter <= 0;
             end 
          endcase       
	  end
end


endmodule