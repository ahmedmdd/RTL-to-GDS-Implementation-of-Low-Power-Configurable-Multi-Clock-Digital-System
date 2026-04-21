module Register_File  #(parameter ADD_IN    = 4,
	                    parameter REG_WIDTH = 8,
	                    parameter DEPTH     = 16 )
(
    input  wire                            WrEn,
    input  wire                            RdEn,
    input  wire                            clk,
    input  wire                            rst,
    input  wire  [ADD_IN-1:0]               Address,
    input  wire  [REG_WIDTH-1:0]            WrData,  
    output reg                             RdData_valid,
    output reg   [REG_WIDTH-1:0]            RdData,
    output wire  [REG_WIDTH-1:0]            REG0,
    output wire  [REG_WIDTH-1:0]            REG1,
    output wire  [REG_WIDTH-1:0]            REG2,
    output wire  [REG_WIDTH-1:0]            REG3
);

    reg [REG_WIDTH-1:0] reg_file [DEPTH-1:0];
    integer  I;
always @(posedge clk or negedge rst) begin
  if (!rst)  
     begin
      RdData_valid <= 1'b0;
      RdData       <= 'b0;
		for(I = 0; I < DEPTH ; I = I+1)begin
			if (I == 2) begin
				reg_file[I] <= 'b100000_01;
			end
			else if (I == 3) begin
				reg_file[I] <= 'b0010_0000;
			end
			else begin
				reg_file[I] <= 'b0;
			end
		end
	  end
	else if (WrEn && !RdEn) 
	  begin
		reg_file[Address] <= WrData;
	  end
	else if (RdEn && !WrEn) 
	  begin
	    RdData <= reg_file[Address];
	    RdData_valid <= 1'b1;
	  end
	else begin
		RdData_valid <= 1'b0;
	end
end

assign REG0 = reg_file[0] ;
assign REG1 = reg_file[1] ;
assign REG2 = reg_file[2] ;
assign REG3 = reg_file[3] ;



endmodule