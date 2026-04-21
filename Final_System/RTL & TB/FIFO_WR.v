module FIFO_WR #( parameter ptr_size = 4)
(
 input                                          w_clk,  
 input                                          w_rst_n,   
 input                                          w_inc,
 input              [ptr_size-1:0]               SYNC_r_ptr,
 output reg         [ptr_size-1:0]               gray_w_ptr,
 output wire        [ptr_size-2:0]               wr_addr,             
 output wire                                    w_full
 );
  
  reg      [ptr_size-1:0]    w_ptr;
// wptr calculations
always @(posedge w_clk or negedge w_rst_n) begin
    if (!w_rst_n) begin
        w_ptr <= 'b0;
    end

    else if(!w_full && w_inc)  begin
      w_ptr <= w_ptr + 1;
    end

end

assign wr_addr = w_ptr[ptr_size-2:0] ;


always @(posedge w_clk or negedge w_rst_n) begin
    if (!w_rst_n) begin
        gray_w_ptr<='b0;
    end

    else  begin
        case(w_ptr)
          4'b0000  :  gray_w_ptr <= 4'b0000;
          4'b0001  :  gray_w_ptr <= 4'b0001;
          4'b0010  :  gray_w_ptr <= 4'b0011;
          4'b0011  :  gray_w_ptr <= 4'b0010;
          4'b0100  :  gray_w_ptr <= 4'b0110;
          4'b0101  :  gray_w_ptr <= 4'b0111;
          4'b0110  :  gray_w_ptr <= 4'b0101;
          4'b0111  :  gray_w_ptr <= 4'b0100;
          4'b1000 :  gray_w_ptr <= 4'b1100;
          4'b1001 :  gray_w_ptr <= 4'b1101;
          4'b1010 :  gray_w_ptr <= 4'b1111;
          4'b1011 :  gray_w_ptr <= 4'b1110;
          4'b1100 :  gray_w_ptr <= 4'b1010;
          4'b1101 :  gray_w_ptr <= 4'b1011;
          4'b1110 :  gray_w_ptr <= 4'b1001;
          4'b1111 :  gray_w_ptr <= 4'b1000;
        endcase   
    end
end

assign w_full = (SYNC_r_ptr[ptr_size-1] != gray_w_ptr[ptr_size-1] && SYNC_r_ptr[ptr_size-2] != gray_w_ptr[ptr_size-2] &&  SYNC_r_ptr[ptr_size-3:0] == gray_w_ptr[ptr_size-3:0])  ;
endmodule