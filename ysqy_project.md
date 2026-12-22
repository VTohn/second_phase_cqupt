2026/12/17

对于五级流水线的思考

刚开始搭建五级流水线，只要是一条指令在五个周期内执行成功就行。不要求五条并行。

1. 现在遇到最大的设计问题是寄存器读端口的竞争。寄存器rs2一般来说会被alu直接读。但是实际上访存指令不仅有rs1+imm的alu运算，如果是存储指令的话rs2中的数据会被作为数据写进内存。 如果此时寄存器被同时读的话出来的数据会被后面的指令干扰。应该在ex或者id阶段任选其一，把rs1 rs2的获取全部放进去。
查询了implementation的时序报告后，我认为放在id比较好。这也要在decoder模块中加入对应的逻辑和输出端口。

实现：异步输出需要的寄存器地址，异步返回并输出数据。最后被id-ex同步输入。

2-0.5. 可以做一个比较大的i-cache，IF部分就做一个发射队列。这样IF阶段就被拆分成两个模块：instruction-fetch&cache / launch_row 

2-0.25. 为了满足alu数据冒险处理模块的需要，也得加一个已发射队列。

2. 如果并行执行有老生常谈的冒险问题：alu数据冒险、访存数据冒险。我现在不打算尝试解决访存数据冒险（那是当然的，也许以后会做什么ls队列吧？）。
对于alu数据冒险，目前来说有两个方法：前递和等待。前递当然能够近乎完全地解决冒险问题，但是这显然不是我目前的主要任务，比较麻烦的也是前递本身可能涉及到时序不稳定之类的事情；
等待则已经有了对应的控制信号，是非常不错的。逻辑大致如下：冒险检测单元（这是完全异步的）会观察已发射队列（当然如果内存访存涉及到stall，则会or逻辑），如果 检测到前面还没有写回而其依赖 即将进入id-ex区间寄存器……………………

is it even necessary? 我们还是直接做前递吧，还要简单些。
前递单元实际上更加简单……不需要分发stall信号，只需要更改id-ex交出的寄存器值…… 

对于同一个寄存器 ~RAR~ ~WAW~ **RAW** ~WAR~ 才是主要的（当然这个是顺序执行的要求）

3. regfile的写入和读出？
在单周期模型中，周期n数据的写回发生在n到n+1的触发沿信号。这里的重点是decoder输出的reg_write写使能信号在触发沿不会变。
但是在流水线CPU中，当进入mem-wb触发沿过去之后，decoder输出的写使能信号才会来到。但是此时时钟触发已经过去。

mem-wb触发沿到来的时候，我们需要保证WE信号有效，wb_addr\wb_data稳定。这里的重点在于WE不能在触发沿附近跳变。寄存器堆的写入信号应该在ex-mem触发器之后就直接被传过来。
我在犹豫什么……WE信号实际上并不重要，WE信号是组合输入进入regfile，并不是随着posedge到来才能被regfile读取？实际上只要写入的数据和addr稳定了之后都能正常写入？

4. 前递模块要怎么实现？
这个东西比较麻烦的就在于要怎么判断现在的依赖是哪一个……我在说什么？
但是我们有一个基本的设计准则是可以确定的，我们前递模块写回的目的一定是ID-EX流水寄存器的对应输入。这个输入有可能是rs1也有可能是rs2。
当然我们之前说过RAW是主要需要避免的东西，也就是前一个指令的rd是后面这个指令的rs1/rs2. 其实这样一来就感觉好处理得多。
if(prev_rd_addr \== curr_rs1_addr) rs1_data_o = prev_rd_data
if(prev_rd_addr == curr_rs2_addr) rs1_data_o = prev_rd_data

当然，虽然curr_rs1/2一定是在id阶段解码后的addr，但这里的prev_rd 可能已经到了后面任意一个阶段，需要在前递模块内部一个buffer？可以是环形缓冲？需要设计读取

问题在于wb的数据到底算哪里的？

| IF | ID | EX | MEM | WB |

当一个指令在ID阶段末尾而其依赖在MEM阶段末尾时，显然无法被转发。因为上升沿来临时还没写进reg
当一条指令在EX阶段末尾呢？更不用说。
但是如果在WB阶段末尾就可以讨论，因为WB阶段就是写回的阶段。在mem_wb寄存器中间的ff一旦来到触发沿t，那么显然的，这个数据可以被看作正在写回。也就是说，如果一条指令在这个触发沿t过后进入ID，就能读到对应的寄存器数据。


那么在id级到id_ex_reg中，我们有：
[id]  - read_register_addrs       - [forward_select]    - register_data         - [id_ex_reg]
                                - [regfiles]
                                                    - control_signal
                                                    - immnum/rd_addr

5. 分支跳转怎么实现？

现在可以做一个静态预测器。当然有什么规律的确实是有点麻烦，直接预测跳转好了。
当前的跳转依赖的是pc_branch所输出的pc_branch_o。这个是一个组合逻辑：当这个时候decoder输出有跳转(pc_branch信号)，那么根据对应的指令给出跳转地址。



---

2026/12/8 23:58 review（alu 接口契约 + 今天提交里的实质 bug）

一、ALU 接口契约（alu.sv:19-40）站不住的地方

1. 端口名 cpm_flag_I（alu.sv:7、81）和契约里写的 cmp_flag_I 对不上，改名根本没做过。后人 grep cmp_flag_I 只会搜到 decoder 的结构体字段，以为 ALU 没这个口。
2. 契约把 cmp_flag 描述成"输出格式开关"，实现里它是 SUB 分支内对 res_count 的覆盖（81-83 行），与 ALU_OP_COUNT_SUB 硬绑。哪天 SLT 换成独立 op 码，SLT 会静默算出 rs1-rs2 塞进 rd，error 还不报。要么把覆盖提到 alu_O 选择处（那里本来就按 aluop[3:2] 分派），要么加保护：if (cpm_flag_I && aluop_I != ALU_OP_COUNT_SUB) alu_sig.error = TRUE;
3. 契约没写 sign_flag_I 的双重身份：它既决定 cmp 的有/无符号，又切 SUB 的两条算式（72-79 行），而两条算式位模式完全相同 —— res_count 不受 sign_flag 影响，只有 cmp 受影响。不写清楚，下一个人会以为 SUB 指令的 sign_flag 会改变减法结果。
4. 契约只列了 BLT/BGE/BLTU/BGEU，漏了 BEQ/BNE。zero 走 sign_flag=0 的 unsigned 减法，位模式一样所以能用，但 equal 类被藏起来了。
5. 经得起检查的部分：aluop[3:2] 编码与 alu_O 选择表（123-129 行）完全对得上（count=00、logic=11、shamt=10、PASS/ERROR 落 01）；decoder 的 cmp_flag 只在 SLT/SLTU/SLTI/SLTIU 置 1（decoder.sv:67、97），与契约第一条一致；分支 sign_flag 极性（decoder.sv:186 BLT/BGE=1、BLTU/BGEU=0）与契约第 33 行一致。

二、今天提交里的实质 bug（不在 alu，但都是今晚 23:54 前提交的）

1. U 型立即数移了两次：imm_u = {inst[31:12], 12'b0}（decoder.sv:42）已含 <<12，120、128 行又 imm_u << 12 → LUI 的 rd 变成 inst[31:12] << 24，AUIPC 同错。
2. LHU（decoder.sv:155-161）三处错：注释写成 LBH；mem_l = LS_BYTE 应为 LS_WORD；load_signed 极性整体反了 —— mem_data.sv:92-99 是 TRUE 才符号扩展，可 decoder 给 LB/LH 置 FALSE、给 LBU/LHU 置 TRUE，等于 LB 零扩展、LBU 符号扩展。今晚 mem_data_tb 失败最大嫌疑就是这条。
3. pc_branch.sv:7 端口声明残缺（input 后面空着，缺逗号和分号）。现在没人例化所以没炸，接进 top 立刻 elaboration 失败。
4. mem_data.sv：82 行和 84-85 行对 current_state 写了两次；102、111-116 行在 posedge 块里用阻塞赋值；48 行 addr_i > DEPTH 应为 >=，且 DEPTH 是字数(256)而 addr 是字节地址，口径不一致；align_checker 对 LB/SB 也会报 unaligned，字节访问本不需要对齐。

三、待办
[ ] alu.sv:7、81 的 cpm_flag_I 改成 cmp_flag_I，改完跑一次 tb 确认
[ ] 修 LHU 三条 + load_signed 极性，重跑 mem_data_tb，看失败是不是就解决了
[ ] 明天：U 型双重移位，给 LUI/AUIPC 各补一条测试

---

2026/12/1 13.38 commit

alu 有错误，但是功能基本实现完全。
下面贴上gpt的纠错

1. cmp 不能直接取 32 位减法结果的最高位。 的有符号和无符号比较都用了这个做法。有符号比较中，0x80000000（-2147483648）减 1 会截断成 0x7fffffff，误报“不小于”；无符号比较中，0 - 0xffffffff 会截断成1，同样误报“不小于”。普通 SUB 的低 32 位结果没错，错的是用它的最高位判断大小。比较应分别用 $signed(rs1) < $signed(rs2) 和 $unsigned(rs1) < $unsigned(rs2)。

    finished.

2. SLT/SLTU/SLTI/SLTIU 的结果没有走通。 把这些指令译成 SUB，但 的数据输出仍然是差值，没有选择比较结果。例如 SLT 比较 3 和 1，应写回 0，当前 ALU 数据口却输出 2。即使修正 cmp，仍需要单独选出 0/1 用于写回。
3. 移位电路本身没看出问题，但译码到不了移位分支。 中，OP_SHAMT_R/I 和对应的 OP_COMMON_R/I 编码相同，前面的 case 分支会先匹配。结果是寄存器移位被译成 ERROR；立即数移位落入没有给 aluop 赋值的路径，可能沿用上一条指令的控制值。ORI/ANDI 也漏在这条路径里。见 。

对于1， $signed() & $unsigned() 函数的具体意义到底是什么？或者说这两个数据类型比较之后到底是什么？
2. 这几个指令是比较。我的行为是将它们直接翻译成减法。也就是说看减法输出的符号位到底是一还是零就好。
3. 这是在OPcode时候的问题，他妈的咋这样？
