module mips(
	input clk, rst
);

wire [31:0]NPC, PCo, ra, rb, im_o, ALUout, DMout, Imm32, GPRwdata;
wire [4:0]rw_i;
wire [1:0]GPRsel, Extsel, ALUsel, rw;
wire j, PCsel, ALU_b, jr, sign, zero, slt, addi, bytesel, PCw, IRw, GPRw, DMw, OF, bgez;

reg [31:0]IR, rar, rbr, ALUor, DR;

PC PC1(NPC, clk, rst, PCw, PCo);
NPC NPC1(PCo, jr ? ra : IR, j, jr, PCsel, zero, bgez, NPC);

im_1k im1(PCo, im_o);

Ctrl Ctrl1(IR[31:26], IR[5:0], IR[20:16], clk, rst, zero, bgez, GPRsel, Extsel, ALUsel, rw, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel, PCw, IRw, GPRw, DMw);

assign GPRwdata = (addi & OF) ? 32'h00000001 : 
						(GPRsel == 2'b00) ? ALUor : 
						(GPRsel == 2'b01) ? DR : 
						(GPRsel == 2'b11) ? PCo : 
						32'b0;
assign rw_i = (addi & OF) ? 5'd30 : 
					(rw == 2'b00) ? IR[15:11] : 
					(rw == 2'b01) ? IR[20:16] : 
					(rw == 2'b10) ? 5'd31 : 
					5'b0;

GPR GPR1(IR[25:21], IR[20:16], rw_i, clk, rst, GPRw, GPRwdata, ra, rb);

Ext Ext1(IR[15:0], Extsel, Imm32);
ALU ALU1(rar, ALU_b ? Imm32 : rbr, ALUsel, sign, slt, ALUout, OF, bgez, zero);

dm_1k dm1(ALUor, rbr, DMw, clk, rst, bytesel, DMout);

always@(posedge clk) begin
	if(IRw)
		IR <= im_o;
	
	rar <= ra;
	rbr <= rb;
	
	ALUor <= ALUout;
	
	DR <= DMout;
end

endmodule