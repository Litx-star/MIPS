module Ctrl(
	input [5:0]opcode, funct, 
	input [4:0]mop, 
	input [31:0]ALUor, 
	input clk, rst, clkl, zero, int_req, //int_req————CP0中断请求信号
	output reg [1:0]GPRsel, ext_sel, ALUsel, WRsel, 
	output reg j, PCsel, ALU_b, jr, sign, slt, addi, bytesel, int, eret, //int：是否是中断
	output reg PCw, IRw, GPRw, DMw, CP0w, epcw, exlset, exlclr//exlset：exl中断标志位置数， exlclr：中断标志位清零
);

reg [3:0]state;
reg clklsgn;

parameter s0 = 4'h0, s1 = 4'h1, s2 = 4'h2, s3 = 4'h3, s4 = 4'h4, s5 = 4'h5, s6 = 4'h6, s7 = 4'h7, s8 = 4'h8, s9 = 4'h9, s10 = 4'ha;
parameter s11 = 4'hb, s12 = 4'hc; //s11进中断 s12cp0/gpr交互
	
always@(posedge clk, posedge rst) begin
if(rst) begin
	state <= s0;
	{GPRsel, ext_sel, ALUsel, WRsel, ALU_b, sign, slt, addi, bytesel, int, eret} <= 15'b0;
end
else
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
				6'b010000: begin
					if (funct == 6'b011000)	//eret
						state <= s10;
					else //mt/fc0
						state <= s12;
				end
				default: state <= s0;
			endcase
		end
		s2: state <= s3;
		s3: state <= int_req ? s11 : s0;
		s4: state <= s5;
		s5: state <= s6;
		s6: state <= int_req ? s11 : s0;
		s7: {state, clklsgn} <= {s8, clkl};//状态转移到 s8（等待外设响应）。clklsgn 缓存当前 clkl 的值，用于后续边沿检测。
		s8: {state, clklsgn} <= 
    			(ALUor[31:8] == 24'h0000_7f) ?  // 条件1：访问的是不是外设地址
        			clklsgn ?                   // 条件2：clklsgn（上一周期的clkl）是否为1
            			{state, clkl} :         // Case 1：保持当前状态，继续等待
            			(clklsgn != clkl) ?     // 条件3：clkl是否发生边沿变化
                			int_req ?           // 条件4：是否有中断请求？
                    			{s11, clkl} :   // Case 2：跳转到中断处理（s11）
                   				{s0, clkl} :    // Case 3：外设操作完成，返回初始状态（s0）
                				{state, clkl} :     // Case 4：未检测到边沿，继续等待
    								int_req ?                       // 非外设地址时，直接检查中断
        								{s11, clkl} : 
        								{s0, clkl};
		s9: state <= int_req ? s11 : s0;
		s10: state <= int_req ? s11 : s0;
		s11: state <= s0;
		s12: state <= int_req ? s11 : s0;
		default: state <= s0;
	endcase
end

always@(state, opcode, funct, zero) begin
	case(state)
		s0: {PCw, IRw, GPRw, DMw, j, jr, PCsel, CP0w, epcw, exlset, exlclr} = 11'b1100_000_0000;
		s1: begin
			{PCw, IRw} = 2'b00;
			{GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel, int, eret} = 18'b0;
			case(opcode)
				6'b0: begin
					case(funct)
						6'b100001: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0000_0000_0000_0000;	//addu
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
				6'b010000: {GPRsel, WRsel, eret, jr} = {(mop == 5'b0) ? 2'b10 : 2'b00,  // GPRsel
     													(mop == 5'b0) ? 2'b01 : 2'b00,  // WRsel，如果是mfc0将cp0读出的数据写入rt（01）
     													{2{funct == 6'b011000}}};        // eret和jr	//mfc0 mtc0 eret
				default: {GPRsel, ext_sel, ALUsel, WRsel, j, PCsel, ALU_b, jr, sign, slt, addi, bytesel} = 16'b0;
			endcase
		end
		s3: GPRw = 1'b1;
		s6: GPRw = 1'b1;
		s8: DMw = 1'b1;
		s9: PCw = zero;
		s10: {GPRw, PCw, exlclr} = {opcode == 6'b000011, 1'b1, {opcode, funct} == 12'b010000_011000};
		s11: {PCw, epcw, exlset, int, jr, GPRw, DMw, CP0w, exlclr} = 18'b11111_0000;//中断标记置1
		s12: {GPRw, CP0w} = {mop == 5'b0, mop == 5'b00100};//mop：MIPS 指令[25:21]
		//mop = 5'b00000 → mfc0（从CP0读取到GPR）。mop = 5'b00100 → mtc0（从GPR写入CP0）。

		default: {PCw, IRw, GPRw, DMw, j, jr, PCsel, CP0w, epcw, exlset, exlclr} = 11'b0;
	endcase
end

endmodule