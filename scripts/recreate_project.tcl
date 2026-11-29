# ============================================================
# recreate_project.tcl
#
# 作用：只用仓库里共享的源码（.sv / .v / .vh / .xdc / .mem）
#       在当前这台机器的 Vivado 上重建一个能打开的工程。
#       .xpr 不入库，所以每个人用这个脚本生成自己的一份。
#
# 用法（在本仓库根目录执行）：
#   vivado -mode batch -source scripts/recreate_project.tcl
#   vivado -mode batch -source scripts/recreate_project.tcl -tclargs <工程目录名>
#
# 例：
#   vivado -mode batch -source scripts/recreate_project.tcl -tclargs ysqy_project
#
# 参数（都可省略）：
#   -tclargs <工程目录名> <输出后缀> <器件型号> <顶层模块>
#   默认：ysqy_project  _local  xc7a200tfbg676-2  （空）
#
# 生成结果：<工程目录名>_local/   （已被 .gitignore 忽略，不会提交）
#
# 兼容性：本脚本只用 Tcl 8.5 语法（不用 lmap / try / string cat），
#         Vivado 2019.x 与 2023.x 都能运行。
# ============================================================

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file dirname $script_dir]

# ---------------- 默认参数 ----------------
set proj_name   "ysqy_project"
set out_suffix  "_local"
set part        "xc7a200tfbg676-2"
set top_module  ""

if {[llength $argv] >= 1} { set proj_name  [lindex $argv 0] }
if {[llength $argv] >= 2} { set out_suffix [lindex $argv 1] }
if {[llength $argv] >= 3} { set part       [lindex $argv 2] }
if {[llength $argv] >= 4} { set top_module [lindex $argv 3] }

set proj_dir [file join $repo_root $proj_name]
if {![file isdirectory $proj_dir]} {
    puts "错误：找不到工程目录 $proj_dir"
    puts "仓库根目录：$repo_root"
    exit 1
}

# 沿用已有 .xpr 的名字；没有 .xpr 就用目录名
set existing_xpr [glob -nocomplain -directory $proj_dir *.xpr]
if {[llength $existing_xpr] > 0} {
    set new_name [file rootname [file tail [lindex $existing_xpr 0]]]
} else {
    set new_name $proj_name
}

set out_dir [file join $repo_root "${proj_name}${out_suffix}"]

puts "=============================================================="
puts " 重建工程：$new_name"
puts " 源码目录：$proj_dir"
puts " 输出目录：$out_dir"
puts " 器件型号：$part"
puts " Vivado  ：[version -short]"
puts "=============================================================="

# ---------------- 递归收集文件 ----------------
proc collect_files {dir ext} {
    set found {}
    if {![file isdirectory $dir]} { return $found }
    foreach item [glob -nocomplain -directory $dir *] {
        if {[file isdirectory $item]} {
            set found [concat $found [collect_files $item $ext]]
        } elseif {[string match -nocase $ext [file extension $item]]} {
            lappend found $item
        }
    }
    return $found
}

# 只收 *.srcs 目录下的内容，避免把生成目录里的东西加进来
set srcs_root {}
foreach d [glob -nocomplain -types d -directory $proj_dir *] {
    if {[string match "*.srcs" [file tail $d]]} {
        lappend srcs_root $d
    }
}
if {[llength $srcs_root] == 0} {
    puts "提示：$proj_name 下没有 *.srcs 目录，将创建一个空工程。"
}

# ---------------- 分类 ----------------
set hdl_files {}
set hdr_files {}
set mem_files {}
set xdc_files {}
set sim_files {}

foreach root $srcs_root {
    set hdl_files [concat $hdl_files [collect_files $root ".sv"]]
    set hdl_files [concat $hdl_files [collect_files $root ".v"]]
    set hdr_files [concat $hdr_files [collect_files $root ".vh"]]
    set hdr_files [concat $hdr_files [collect_files $root ".svh"]]
    set mem_files [concat $mem_files [collect_files $root ".mem"]]

    foreach d [glob -nocomplain -types d -directory $root "constrs_*"] {
        set xdc_files [concat $xdc_files [collect_files $d ".xdc"]]
    }
}

# 仿真目录里的 HDL 单独归到 sim_1
set all_hdl $hdl_files
set hdl_files {}
foreach f $all_hdl {
    if {[string match "*/sim_*/*" $f]} {
        lappend sim_files $f
    } else {
        lappend hdl_files $f
    }
}

# ---------------- 建工程 ----------------
create_project $new_name $out_dir -part $part -force

if {[llength $hdl_files] > 0} {
    add_files -norecurse -fileset sources_1 $hdl_files
    puts "设计源文件：[llength $hdl_files] 个"
}
if {[llength $hdr_files] > 0} {
    add_files -norecurse -fileset sources_1 $hdr_files
    catch { set_property file_type "Verilog Header" [get_files -quiet $hdr_files] }
    puts "头文件：[llength $hdr_files] 个"
}
if {[llength $mem_files] > 0} {
    catch { add_files -norecurse -fileset sources_1 $mem_files }
    puts "存储器初始化文件：[llength $mem_files] 个"
}
if {[llength $xdc_files] > 0} {
    add_files -norecurse -fileset constrs_1 $xdc_files
    puts "约束文件：[llength $xdc_files] 个"
}
if {[llength $sim_files] > 0} {
    add_files -norecurse -fileset sim_1 $sim_files
    puts "仿真文件：[llength $sim_files] 个"
}

# ---------------- 顶层与编译顺序 ----------------
if {$top_module ne ""} {
    set_property top $top_module [get_filesets sources_1]
    puts "顶层模块：$top_module"
} else {
    puts "未指定顶层模块（第 4 个参数可指定，例如 -tclargs ysqy_project _local xc7a200tfbg676-2 riscv_top）"
}

catch { update_compile_order -fileset sources_1 }

puts "=============================================================="
puts " 完成。用 Vivado 打开："
puts "   [file join $out_dir ${new_name}.xpr]"
puts " 该目录已被 .gitignore 忽略，不会提交，也不影响别人。"
puts "=============================================================="
