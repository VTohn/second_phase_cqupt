# CQUPT CPU 集训队 第二阶段考核 第三组

## 仓库里放什么

只放源码。工程文件（`.xpr`）和所有生成物都不入库。

| 类别 | 文件 | 位置 |
|---|---|---|
| 设计源码 | `.sv` `.v` `.vh` `.svh` | `*_project/*.srcs/sources_1/` |
| testbench | `.sv` `.v` | `*_project/*.srcs/sim_1/` |
| 约束 | `.xdc` | `*_project/*.srcs/constrs_1/` |
| 初始化数据 | `.mem` `.coe` | 随设计源码放 |

不提交的：`*.xpr`、`*.cache/`、`*.runs/`、`*.sim/`、`*.hw/`、`*.ip_user_files/`、`*.dcp`、`*.bit`。

## Vivado 版本

组内有人用 2019.2，有人用 2023.2，两种都能开工。

工程文件 `.xpr` 不入库，因为：

- 用 2019.2 打开 2023.2 保存的 `.xpr`，Vivado 会直接拒绝，没有降级选项；
- 用 2023.2 打开 2019.2 的 `.xpr`，会提示升级并重写文件，之后 2019.2 就打不开了。

所以**各人只用自己版本生成的工程，不打开别人的 `.xpr`**。共享的是源码。

固定约定：

- 器件：`xc7a200tfbg676-2`
- 顶层模块：（用哪个模块当顶层，填入这里）

## 第一次开始干活

```bash
git clone <仓库地址>
cd second_phase_cqupt
vivado -mode batch -source scripts/recreate_project.tcl -tclargs ysqy_project
```

脚本会生成 `ysqy_project_local/`，里面是能在你本机 Vivado 打开的工程：

```bash
vivado ysqy_project_local/ysqy_project_local.xpr
```

`_local` 目录已被 `.gitignore` 忽略，不会误提交。

指定顶层模块：

```bash
vivado -mode batch -source scripts/recreate_project.tcl \
  -tclargs ysqy_project _local xc7a200tfbg676-2 riscv_top
```

## 每天的工作流程

```bash
git pull                                  # 先拉别人的改动
# 在 Vivado 里改代码、保存
git status                                # 看改了哪些文件
git add ysqy_project/ysqy_project.srcs/sources_1/new/alu.sv
git commit -m "修复 ALU 加法溢出判断"
git push
```

新增源文件后，记得先在自己工程里 `Add Sources` 跑通，再 `git add` 对应的 `.sv`。只加文件而不提交，队友那边是没有的。

## 常见问题

**报错：工程由更高版本的 Vivado 创建**

说明你打开了别人 2023.2 的 `.xpr`。删掉它，用 `recreate_project.tcl` 重建自己的。

**pull 之后 Vivado 里看不到新文件**

`.xpr` 不入库，文件列表不会自动更新。关掉工程，重新跑一次 `recreate_project.tcl`。

**误提交了一堆 `.rpt` `.dcp`**

```bash
git rm -r --cached ysqy_project/ysqy_project.runs
git commit -m "移除误提交的生成文件"
```

`--cached` 只把文件移出 Git，硬盘上的文件不会删。

**`git push` 被拒绝**

队友先推了新提交，先 `git pull`，再 `git push`。
