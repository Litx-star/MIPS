module ALU(
	input [31:0]inA, inB, 
	input [1:0]ALUsel, 
	input sign, slt, 
	output reg [31:0]numout, 
	output reg OF, 
	output bgez, zero
);
reg OFO;
reg [30:0] waste;

always@(inA, inB, ALUsel, sign)
begin
	case(ALUsel)
		2'b00: {OFO, numout} = sign ? {inA[31], inA} + {inB[31], inB} : inA + inB;
		2'b01: begin 
			if(slt)
				{numout[0], OFO, waste, numout[31:1]} = {{inA[31], inA} - {inB[31], inB}, 31'b0};
			else
				{OFO, numout} = sign ? {inA[31], inA} - {inB[31], inB} : inA - inB;
		end
		2'b10: {OFO, numout} = {1'b0, inA | inB};
		default: {OFO, numout} = 33'b0;
	endcase
end

always@(OFO, sign, numout[31])
begin
	if(sign)//带符号数
		OF = OFO ^ numout[31];
	else	//无符号数
		OF = OFO;
end

assign zero = !numout;
assign bgez = !inA[31];

endmodule