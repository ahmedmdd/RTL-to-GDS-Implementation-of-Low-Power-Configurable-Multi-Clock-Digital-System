module ClkDiv (
	input i_ref_clk,          // Reference Clock
	input i_rst_n,            // Asynchronous reset active low
	input i_clk_en,           // Clock Divider Enable
	input [7:0] i_div_ratio,  // The integer division ratio
	output o_div_clk          // Output Clock
);

reg divided_clk;
reg [7:0] counter;
wire clk_div_en, odd;
wire [6:0] half_period;

assign half_period = i_div_ratio>>1;                                      // dividing by two to get half period
assign odd = i_div_ratio[0];                                              // flag to indicate div_ratio odd or even
assign clk_div_en = (i_clk_en && (i_div_ratio!=0) && (i_div_ratio!=1));   // indicate if clock is divided or passed


always @(posedge i_ref_clk or negedge i_rst_n) begin
	if(~i_rst_n) begin
		divided_clk <= 1'b1;                // resetting divided clock
		counter     <= 8'b0;                // resetting counter to zero (to make a full cycle after reset)
	end 
	else if (clk_div_en && odd && (counter==half_period||counter==i_div_ratio)) begin  //enabled odd division (reached half or full cycle)
		if (counter==half_period) begin            // reached half period (n-1)/2 of original period (n is odd divr_atio)
			divided_clk <= ~divided_clk;           // half cycle toggle
			counter     <= counter + 1;            // continue counting to reach full cycle
		end
		else begin
			divided_clk <= ~divided_clk;           // full cycle toggle
			counter     <= 8'b1;                   // resetting counter to one (considering regs delay)
		end
	end
	else if ( clk_div_en && !odd && (counter==half_period) ) begin //enabled even division (reached half or full cycle)
		divided_clk <= ~divided_clk;               // half/full cycle toggle
		counter     <= 8'b1;                       // resetting counter to one (considering regs delay)
	end
	else begin
		counter     <= counter + 1;                  // didn't reach half or full period (still counting)
	end
end

// passing zero if reset and devided clock if enabled otherwise passing original clock
assign o_div_clk = (!i_rst_n)? 1'b0 : (clk_div_en)? divided_clk : i_ref_clk;  

endmodule