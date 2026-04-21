module FIFO_MEM_CNTRL  #( parameter ptr_size   = 4,
  parameter fifo_depth = 8,
  parameter data_size  = 8)
 (
	input  wire                    w_clk,
    input  wire                    w_rst_n, 
    input  wire                    w_inc,
    input  wire                    w_full,
    input  wire   [ptr_size-2:0]    wr_addr,
    input  wire   [ptr_size-2:0]    rw_addr,
    input  wire   [data_size-1:0]   w_data,  
    output wire   [data_size-1:0]   r_data
);

  
  reg [7:0]     i;
  reg [data_size-1:0] fifo_mem [fifo_depth -1:0];

always @(posedge w_clk or negedge w_rst_n) begin
	if (!w_rst_n) 
	  begin
		for ( i = 0; i < fifo_depth; i = i+1 ) begin
			fifo_mem [i] <= 8'b0; 
		end
	  end
	else if (w_inc && !w_full) begin
		fifo_mem[wr_addr] <= w_data;
	  end
   end

assign r_data = fifo_mem[rw_addr];

endmodule
