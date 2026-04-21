module SYS_CTRL (
	input                      clk, 
	input                      rst,
	input      [15:0]           ALU_OUT,
	input                      OUT_VALID,
	input      [7:0]           RdData,
	input                      RdData_Valid,
	input      [7:0]           RX_P_Data,
	input                      RX_D_VLD,
	input                      FIFO_FULL,
	output reg [3:0]           ALU_FUN,
	output reg                 ALU_EN,
	output reg                 CLKgate_EN,
	output reg [3:0]           Address,
	output reg                 WrEn,
	output reg                 RdEn,
	output reg [7:0]           WrData,
	output reg [7:0]           TX_P_Data,
	output reg                 TX_D_Valid
);


parameter [3:0]	IDLE                  = 4'b0000,
	            RF_Wr_Addr            = 4'b0001,
	            RF_Wr_Data            = 4'b0011,
	            RF_Rd_Addr            = 4'b0010,
	            OUT_RF_Rd_DATA        = 4'b0110,
	            ALU_Operand_A         = 4'b0111,
	            ALU_Operand_B         = 4'b0101,
	            ALU_FUN_S             = 4'b0100,
	            ALU_DATA_STORE        = 4'b1100,
	            ALU_DATA_FIRST_BYTE   = 4'b1101,
	            ALU_DATA_SEC_BYTE     = 4'b1111;

reg [3:0] current_state, next_state;
reg [15:0] ALU_OUT_REG;

                    
always @(posedge clk or negedge rst) begin
	if(!rst) begin
		current_state <= IDLE;
	end 
	else begin
		current_state <= next_state;
	end
end

// next state logic
always @(*) begin
	case (current_state)
		IDLE : begin
           if (RX_D_VLD) begin  
             case(RX_P_Data)
             8'hAA : begin
                      next_state = RF_Wr_Addr;
                     end
             8'hBB : begin
                      next_state = RF_Rd_Addr;
                     end  
             8'hCC : begin
                      next_state = ALU_Operand_A;
                     end
             8'hDD : begin
                      next_state = ALU_FUN_S;
                     end    
             default : begin
                 next_state = IDLE;
                     end           
               endcase
            end  
            else begin
                    next_state = IDLE;  
                  end     
            end

		RF_Rd_Addr : begin 
			if (RX_D_VLD) begin
				next_state = OUT_RF_Rd_DATA;
			end
			else begin
				next_state = RF_Rd_Addr;
			end
		end

		OUT_RF_Rd_DATA : begin
			if (RdData_Valid) begin
				next_state = IDLE;
			end
			else begin
				next_state = OUT_RF_Rd_DATA;
			end
		end

		RF_Wr_Addr : begin 
			if (RX_D_VLD) begin
				next_state = RF_Wr_Data;
			end
			else begin
				next_state = RF_Wr_Addr;
			end
		end

		RF_Wr_Data : begin 
			if (RX_D_VLD) begin
				next_state = IDLE;
			end
			else begin
				next_state = RF_Wr_Data;
			end
		end

		ALU_Operand_A : begin 
			if (RX_D_VLD) begin
				next_state = ALU_Operand_B;
			end
			else begin
				next_state = ALU_Operand_A;
			end
		end

		ALU_Operand_B : begin 
			if (RX_D_VLD) begin
				next_state = ALU_FUN_S;
			end
			else begin
				next_state = ALU_Operand_B;
			end
		end

		ALU_FUN_S : begin 
			if (RX_D_VLD) begin
				next_state = ALU_DATA_STORE;
			end
			else begin
				next_state = ALU_FUN_S;
			end
		end

		ALU_DATA_STORE : begin
			if (OUT_VALID) begin
				next_state = ALU_DATA_FIRST_BYTE;
			end
			else begin
				next_state = ALU_DATA_STORE;
			end
		end

		ALU_DATA_FIRST_BYTE : begin
			next_state = ALU_DATA_SEC_BYTE;
		end

		default : begin
               next_state = IDLE;
              end
	endcase
end


// output logic 
always @(posedge clk or negedge rst) begin
	if(!rst) begin
		ALU_FUN    <= 'b0; 
		ALU_EN     <= 1'b0;
        CLKgate_EN <= 1'b0;
		Address    <= 'b0;
		WrEn       <= 1'b0; 
		RdEn       <= 1'b0; 
		WrData     <= 'b0;
		TX_P_Data  <= 'b0;
	    TX_D_Valid <= 1'b0;
        ALU_OUT_REG <= 'b0;
	end 
	else begin
		case (current_state)
			RF_Wr_Addr : begin 
				if (RX_D_VLD) begin
					Address <= RX_P_Data;
				end
			end

			RF_Wr_Data : begin 
				if (RX_D_VLD) begin
					WrData        <= RX_P_Data;
					WrEn          <= 1'b1;
				end
				else begin
					WrEn <= 1'b0;
				end
			end

            RF_Rd_Addr : begin 
				if (RX_D_VLD) begin
					Address <= RX_P_Data;
					RdEn          <= 1'b1;
				end
				else begin
					RdEn <= 1'b0;
				end
			end

			OUT_RF_Rd_DATA : begin
				if (RdData_Valid && !FIFO_FULL) begin
					TX_P_Data  <= RdData;
					TX_D_Valid <= 1'b1;
				end
				else begin
					TX_D_Valid <= 1'b0;
				end
			end

			ALU_Operand_A : begin 
				if (RX_D_VLD) begin
					Address <= 'b00;
					WrData        <= RX_P_Data;
					WrEn          <= 1'b1;
				end
				else begin
					WrEn <= 1'b0;
				end
			end
			
			ALU_Operand_B : begin 
				if (RX_D_VLD) begin
					Address <= 'b01;
					WrData        <= RX_P_Data;
					WrEn          <= 1'b1;
				end
				else begin
					WrEn <= 1'b0;
				end
			end

			ALU_FUN_S : begin 
				CLKgate_EN <= 1'b1; 
				if (RX_D_VLD) begin
					ALU_FUN <= RX_P_Data;
					ALU_EN  <= 1'b1; 
				end
				else begin
					ALU_EN  <= 1'b0;
				end
			end
			ALU_DATA_STORE : begin
				CLKgate_EN <= 1'b1; 
				if (OUT_VALID) begin
					ALU_OUT_REG <= ALU_OUT;
				end
			end
			ALU_DATA_FIRST_BYTE : begin
				CLKgate_EN <= 1'b1; 
				if (!FIFO_FULL) begin
					TX_P_Data  <= ALU_OUT_REG[7:0];
				    TX_D_Valid <= 1'b1;
				end
				
			end
			ALU_DATA_SEC_BYTE : begin
				CLKgate_EN <= 1'b1; 
				if (!FIFO_FULL) begin
					TX_P_Data  <= ALU_OUT_REG[15:8];
				    TX_D_Valid <= 1'b1;
				end
				
			end
			default : begin
				ALU_EN <= 1'b0; 
				CLKgate_EN <= 1'b0;
				WrEn <= 1'b0;
			    RdEn <= 1'b0; 
				TX_D_Valid <= 1'b0;
			end
		endcase
	end
end


endmodule
