module fifo_TOP 
#(parameter DATA_WIDTH  = 8) 
 (  input                 w_clk,                                    
    input                 w_rst_n,                                    
    input                 w_inc,                                    
    input                 r_clk,                                    
    input                 r_rst_n,                                    
    input                 r_inc,                                    
    input  [7:0]          WR_Data,                 
    output                Full,                                   
    output                Empty,                                   
    output [7:0]          RD_Data                 
);

wire [2:0] r_addr, w_addr;
wire [3:0] gray_w_ptr, gray_r_ptr, SYNC_w_ptr, SYNC_r_ptr;


FIFO_WR U_FIFO_WR (  
    .w_full      (Full),
    .w_clk     (w_clk),
    .w_rst_n    (w_rst_n),
    .w_inc     (w_inc),
    .SYNC_r_ptr(SYNC_r_ptr),
    .gray_w_ptr(gray_w_ptr),
    .wr_addr    (w_addr)
);

FIFO_RD U_FIFO_RD (  
    .r_empty     (Empty),
    .gray_r_ptr(gray_r_ptr),
    .SYNC_w_ptr(SYNC_w_ptr),
    .r_clk     (r_clk),
    .r_rst_n     (r_rst_n),
    .r_inc     (r_inc),
    .rw_addr    (r_addr)
);

DF_SYNC U_DF_SYNC_W(
    .clk  (r_clk),
    .rst(r_rst_n),
    .ASYN_ptr(gray_w_ptr),
    .SYNC_ptr  (SYNC_w_ptr)
);

DF_SYNC U_DF_SYNC_R (
    .clk  (w_clk),
    .rst(w_rst_n),
    .ASYN_ptr(gray_r_ptr),
    .SYNC_ptr  (SYNC_r_ptr)
);

FIFO_MEM_CNTRL  U_FIFO_MEM_CNTRL (
    .w_clk  (w_clk),
    .w_rst_n  ( w_rst_n),
    .w_inc  (w_inc),
    .w_full   (Full),
    .rw_addr (r_addr),
    .wr_addr (w_addr),
    .r_data(RD_Data),
    .w_data(WR_Data)
);

endmodule
