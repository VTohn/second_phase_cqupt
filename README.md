# CQUPT CPU 集训队 第二阶段考核 第三组

## 仓库里放什么

仓库只放 Vivado 工程的源文件，不放工程配置文件和自动生成文件。

| 类别 | 文件 | 推荐位置 |
|---|---|---|
| 设计源码 | `.sv` `.v` `.vh` `.svh` | `ysqy_project/ysqy_project.srcs/sources_1/` |
| testbench | `.sv` `.v` | `ysqy_project/ysqy_project.srcs/sim_1/` |
| 约束 | `.xdc` | `ysqy_project/ysqy_project.srcs/constrs_1/` |
| 初始化数据 | `.mem` `.coe` | 工程源码目录中 |

下面这些文件不提交：

```text
*.xpr
*.cache/
*.runs/
*.sim/
*.hw/
*.ip_user_files/
*.gen/
*.dcp
*.bit
*.bin
*.rpt
*.jou
*.log
```

## Vivado 版本

组内可以使用 Vivado 2019.2 或 Vivado 2023.2。每个人在自己的电脑上用已安装的版本创建和打开本地工程。

`.xpr` 是 Vivado 的工程配置文件，和 Vivado 版本及本机路径有关，因此不提交。共享的是设计源码、testbench、约束和初始化数据。

不要用 2019.2 打开别人用 2023.2 保存的工程，也不要用 2023.2 打开后保存别人用 2019.2 创建的工程。每个人管理自己电脑上的 `.xpr`。

固定器件：

```text
xc7a200tfbg676-2
```

## 第一次开始干活

先下载仓库：

```bash
git clone <仓库地址>
cd second_phase_cqupt
```

然后在 Vivado GUI 中创建工程：

1. 选择 **Create Project**。
2. 工程名使用 `ysqy_project`。
3. 工程位置选择这个 Git 仓库目录。
4. 选择 **RTL Project**。
5. 选择器件 `xc7a200tfbg676-2`。
6. 在 **Add Sources** 中添加 design、testbench、约束和初始化数据。
7. 在 Vivado 中运行综合或仿真，确认工程正常。

建议让 Vivado 把文件放在仓库中的工程目录下，例如：

```text
ysqy_project/
├── ysqy_project.xpr                 # 本地文件，不提交
└── ysqy_project.srcs/
    ├── sources_1/                   # design
    ├── sim_1/                       # testbench
    └── constrs_1/                   # 约束
```

创建文件时使用 Vivado 的：

```text
Add Sources → Create File
```

文件保存到仓库目录内，并且不要放进 `.cache`、`.runs`、`.sim` 等自动生成目录。

## 每天的工作流程

先获取队友的修改：

```bash
git pull
```

然后在 Vivado GUI 中打开自己电脑上的 `.xpr`，修改或新增源码。完成后检查 Git 状态：

```bash
git status
```

提交源码文件：

```bash
git add ysqy_project/ysqy_project.srcs/
git commit -m "添加 ALU 模块"
git push
```

也可以只添加指定文件：

```bash
git add ysqy_project/ysqy_project.srcs/sources_1/new/alu.sv
git commit -m "修复 ALU 加法逻辑"
git push
```

`.xpr` 和 Vivado 生成文件即使出现在工作目录中，也会被 `.gitignore` 自动忽略。

## 队友新增文件后

执行：

```bash
git pull
```

如果 Vivado 的 Sources 窗口没有自动显示新文件，在 GUI 中使用：

```text
Add Sources → Add or Create Design Sources
```

选择队友提交的 `.sv`、`.v`、`.vh` 或 `.svh` 文件。testbench 和约束文件也用对应的 **Add Sources** 功能加入自己的本地工程。

## 常见问题

### 报错“工程由更高版本的 Vivado 创建”

说明打开了别人的 `.xpr`。关闭这个工程，在自己电脑上重新用 Vivado GUI 创建一个工程，并重新添加仓库中的源文件。

### `git status` 看不到新建的文件

检查文件是否放在 `.cache`、`.runs`、`.sim`、`.hw` 等生成目录中。如果文件放在这些目录里，移动到 `sources_1`、`sim_1` 或 `constrs_1` 下。

### 误提交了生成文件

```bash
git rm -r --cached ysqy_project/ysqy_project.runs
git commit -m "移除误提交的生成文件"
git push
```

`--cached` 只把文件从 Git 索引中移除，硬盘上的文件不会删除。

### `git push` 被拒绝

队友先推送了新的提交，先执行：

```bash
git pull
```

处理冲突后再执行：

```bash
git push
```

### 检查文件是否被忽略

```bash
git check-ignore -v ysqy_project/ysqy_project.xpr
```

有输出表示文件被忽略。没有输出表示文件没有被忽略。
