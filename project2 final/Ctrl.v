module Ctrl(
	input [5:0]opcode, funct, 
	input [4:0]rt, 
	input clk, rst, zero, bgez, 
	output reg [1:0]GPRsel, ext_sel, ALUsel, WRsel, 
	output reg j, PCsel, ALU_b, jr, sign, slt, addi, bytesel, 
	output reg PCw, IRw, GPRw, DMw
);

reg [3:0]state;
parameter s0 = 4'h0, s1 = 4'h1, s2 = 4'h2, s3 = 4'h3, s4 = 4'h4, s5 = 4'h5, s6 = 4'h6, s7 = 4'h7, s8 = 4'h8, s9 = 4'h9, s10 = 4'ha;

initial
	state = s0;
	
always@(posedge clk, posedge rst) begin
	if(rst) begin
		state <= s0;
		{GPRsel, ext_sel, ALUsel, WRsel, ALU_b, sign, slt, addi, bytesel} <= 13'b0;
	end
	else begin
		case(state)
			s0: state <= s1;
			s1: begin
				case(opcode)
					6'b0: begin
						case(funct)
							6'b100001: state <= s2;		//addu
							6'b100011: state <= s2;	//subu
							6'b001000: state <= s10;	//jr
							6'b101010: state <= s2;	//slt
							default: state <= s0;
						endcase
					end
					6'b001101: state <= s2;	//ori
					6'b001111: state <= s2;	//lui
					6'b100011: state <= s4;	//lw
					6'b101011: state <= s7;	//sw
					6'b000100: state <= s9;	//beq
					6'b000010: state <= s10;	//j
					6'b000011: state <= s10;	//jal
					6'b001000: state <= s2;	//addi
					6'b001001: state <= s2;	//addiu
					6'b100000: state <= s4;	//lb
					6'b101000: state <= s7;	//sb
					6'b000001: if(rt == 5'b00001) state <= s9; //bgez
					default: state <= s0;
				endcase
			end
			s2: state <= s3;
			s3: state <= s0;
			s4: state <= s5;
			s5: state <= s6;
			s6: state <= s0;
			s7: state <= s8;
			s8: state <= s0;
			s9: state <= s0;
			s10: state <= s0;
			default: state <= s0;
		endcase
	end
end

always@(state, opcode, funct, zero) begin
	case(state)
		s0: {PCw, IRw, GPRw, DMw, j, jr, PCsel} = 7'b1100000;
		s1: begin
			{PCw, IRw} = 2'b00;
			{GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0;
			case(opcode)
				6'b0: begin
					case(funct)
						6'b100001: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0000_0000_0000_0000;		//addu
						6'b100011: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0000_0100_0000_0000;	//subu
						6'b001000: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0000_0000_0001_0000;	//jr
						6'b101010: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0000_0100_0000_1100;	//slt
						default: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0;
					endcase
				end
				6'b001101: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0000_1001_0010_0000;	//ori
				6'b001111: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0010_1001_0010_0000;	//lui
				6'b100011: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0101_0001_0010_1000;	//lw
				6'b101011: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0001_0000_0010_1000;	//sw
				6'b000100: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0000_0100_0100_1000;	//beq
				6'b000010: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0000_0000_1000_0000;	//j
				6'b000011: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b1100_0010_1000_0000;	//jal
				6'b001000: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0001_0001_0010_1010;	//addi
				6'b001001: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0000_0001_0010_0000;	//addiu
				6'b100000: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0101_0001_0010_1001;	//lb
				6'b101000: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0001_0000_0010_1001;	//sb
				6'b000001: begin
					if(rt == 5'b00001) //bgez
						{GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 17'b0000_0000_0100_1000;
				end
				default: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0;
			endcase
		end
		s3: GPRw = 1'b1;
		s6: GPRw = 1'b1;
		s8: DMw = 1'b1;
		s9: PCw = ((opcode == 6'b000100) & zero) | ((opcode == 6'b000001) & bgez);
		s10: {GPRw, PCw} = {opcode == 6'b000011, 1'b1};
		default: {PCw, IRw, GPRw, DMw, j, jr, PCsel} = 7'b0000000;
	endcase
end

endmodule