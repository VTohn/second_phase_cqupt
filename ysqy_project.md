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
