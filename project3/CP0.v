module CP0(
	input [31:0]PC, din, //PC连PCo保存到epc，din连rb，写入数据
	input [5:0]hwint, //中断来源
	input [4:0]addr, //寄存器地址，IR[15:11]——rd
	input clk, rst, w_en, epc_w, exl_set, exl_clr, 
	output [31:2]epc, //接NPC
	output [31:0]dout, //接GPR_WD
	output int_req //中断请求，接Ctrl
);
//sr $12, cause $13, epc $14, prid $15
//sr手动写入
reg [31:0]prid; //特征信息存放
//sr寄存器
reg [15:10]sr_intaddr; //记录允许的中断，与cause位数一一对应
reg sr_exl; //中断标记
reg sr_ie;  //中断使能
//cause寄存器
reg [15:10]cause_ip; //记录有效中断
// 异常程序计数器
reg [31:2]epc;       // 保存异常发生地址(低2位总是0)



always@(posedge clk, posedge rst) begin
    if(rst) begin  // 复位初始化
        {sr_intaddr, sr_exl, sr_ie} <= 8'b0;  // 清空状态寄存器
        cause_ip <=8'b0;                      // 清空中断挂起位
        epc <= 30'b0;                         // 清空EPC
        prid <= 32'h00810975;                 // 设置处理器ID(固定值)
    end
    else begin
        // 锁存当前硬件中断信号
        cause_ip <= hwint|cause_ip;
            
        // 寄存器写操作
        if(w_en) begin
            case(addr)
                5'd12: {sr_intaddr, sr_exl, sr_ie} <= {din[15:10], din[1:0]};  // 写状态寄存器
                5'd13: cause_ip <= din[15:10];  // 写原因寄存器(只写中断挂起位)
                5'd14: epc <= din[31:2];        // 写EPC寄存器
                default: ;                      // 其他地址无操作
            endcase
        end
        else begin  // 非写操作时的特殊处理
            if(epc_w)     // 异常时保存PC到EPC
                    epc <= PC[31:2];
            if(exl_set)   // 设置异常级别(进入异常状态)
                    sr_exl <= 1'b1;
            else if(exl_clr)  // 清除异常级别(退出异常状态)
                    sr_exl <= 1'b0;
        end
    end
end


assign int_req = |(cause_ip & sr_intaddr) & ~sr_exl & sr_ie;//检测是否需要中断
	//1. cause_ip & sr_intaddr: 已发生的中断且被使能的中断
    // 2. ~sr_exl: 不处于异常状态
    // 3. sr_ie: 全局中断使能开启
 
// 读数据多路选择器
assign dout = (addr == 5'd12) ? {16'b0, sr_intaddr, 8'b0, sr_exl, sr_ie} :  // 读状态寄存器，看允许哪些中断
              (addr == 5'd13) ? {16'b0, cause_ip, 10'b0} :  // 读cause寄存器，记录哪些中断有效
              (addr == 5'd14) ? {epc, 2'b00} :              // 读EPC寄存器，查看异常发生的地址
              (addr == 5'd15) ? prid :                      // 读处理器ID
              32'b0;                                        // 默认返回0

endmodule

