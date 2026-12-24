# RV32I 插入排序裸机测试

已生成机器码，无需再次编译即可在 Vivado 中使用。

## Vivado GUI 操作

1. 打开原来的 `ysqy_project.xpr`，关闭正在运行的仿真。
2. 备份工程 `ysqy_project.srcs/sources_1/new/Mem.mem`，然后使用本目录的 `Mem.mem` 覆盖它。不要在工程中同时添加两个同名 MEM 文件。原 CPU 的 RTL 不需要修改。
3. 在 Vivado 中选择 Add Sources → Add or Create Simulation Sources，添加本目录的 `tb_sort_demo.sv`。
4. 在 Simulation Sources 中右键 `tb_sort_demo` → Set as Top。
5. Run Simulation → Run Behavioral Simulation，再执行 Run All（Tcl Console 输入 `run all`）。
6. 查看 Tcl Console 是否出现 PASS。若超时或报错，保留现场，查看 PC、指令、数据 RAM 和流水线信号。

## 预期结果

| 数据 RAM 字节地址 | 数组索引 | 期望值 |
| --- | --- | --- |
| 0x180 | 96 | 600d600d（完成标志） |
| 0x184 | 97 | 000006c8（总和 1736） |
| 0x188 | 98 | b2908588（校验值） |

排序数组位于 mem[64] 至 mem[79]。Testbench 同时检查所有 16 个元素以及总和、校验值；10000 周期未完成会报 TIMEOUT。

## 修改程序后重新编译

在本目录执行 `bash build.sh`，会重新生成 ELF、BIN、反汇编以及 Mem.mem。重新将 Mem.mem 复制到原工程并启动仿真。

`run.sh` 是可选的命令行 XSim 仿真脚本，使用 GUI 时不必执行。

测试结束后恢复原工程的 Mem.mem，并将仿真顶层切回 tb_top。
