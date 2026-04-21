module FIFO_RD #( parameter ptr_size = 4)
(
 input                                          r_clk,  
 input                                          r_rst_n,   
 input                                          r_inc,
 input              [ptr_size-1:0]               SYNC_w_ptr,
 output reg         [ptr_size-1:0]               gray_r_ptr,
 output wire        [ptr_size-2:0]               rw_addr,             
 output wire                                    r_empty
 );
  
  reg      [ptr_size-1:0]    r_ptr;
// wptr calculations
always @(posedge r_clk or negedge r_rst_n) begin
    if (!r_rst_n) begin
        r_ptr <= 'b0;
    end

    else if(!r_empty && r_inc)  begin
      r_ptr <= r_ptr + 1;
    end

end

assign rw_addr = r_ptr[ptr_size-2:0] ;


always @(posedge r_clk or negedge r_rst_n) begin
    if (!r_rst_n) begin
        gray_r_ptr<='b0;
    end

    else  begin
        case(r_ptr)
          4'b0000  :  gray_r_ptr <= 4'b0000;
          4'b0001  :  gray_r_ptr <= 4'b0001;
          4'b0010  :  gray_r_ptr <= 4'b0011;
          4'b0011  :  gray_r_ptr <= 4'b0010;
          4'b0100  :  gray_r_ptr <= 4'b0110;
          4'b0101  :  gray_r_ptr <= 4'b0111;
          4'b0110  :  gray_r_ptr <= 4'b0101;
          4'b0111  :  gray_r_ptr <= 4'b0100;
          4'b1000 :  gray_r_ptr <= 4'b1100;
          4'b1001 :  gray_r_ptr <= 4'b1101;
          4'b1010 :  gray_r_ptr <= 4'b1111;
          4'b1011 :  gray_r_ptr <= 4'b1110;
          4'b1100 :  gray_r_ptr <= 4'b1010;
          4'b1101 :  gray_r_ptr <= 4'b1011;
          4'b1110 :  gray_r_ptr <= 4'b1001;
          4'b1111 :  gray_r_ptr <= 4'b1000;
        endcase   
    end
end

assign r_empty = (SYNC_w_ptr == gray_r_ptr)  ;

endmodule