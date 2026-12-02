# NASM 汇编器的路径。`:=` 会在 make 读到这一行时确定变量的值。
NASM := tool/nasm.exe
# QEMU 的 x86 PC 模拟器路径。
QEMU := tool/qemu/qemu-system-i386.exe
# `?=` 只在变量尚未定义时赋值，因此可以从命令行覆盖这些参数。
# `-display sdl` 打开虚拟机窗口，`-boot order=c` 优先从第一块虚拟硬盘启动。
QEMU_FLAGS ?= -display sdl -boot order=c

# 默认构建第二版。用 make VERSION=1 run 启动第一版。
VERSION ?= 2
# 源码和构建产物都放在所选版本的目录下。
VERSION_DIR := code/version$(VERSION)
# 每个版本的 image.mk 列出要拼接的二进制文件及其顺序。
IMAGE_CONFIG := $(VERSION_DIR)/image.mk
include $(IMAGE_CONFIG)
# 为每个二进制文件名加上版本目录。
SECTOR_IMAGES := $(addprefix $(VERSION_DIR)/,$(SECTORS))
# 各版本生成自己的磁盘镜像，供 QEMU 读取。
DISK_IMAGE := $(VERSION_DIR)/disk.img

# 把 all 和 run 声明为操作目标，即使存在同名文件也会按规则处理。
.PHONY: all run
# 构建命令失败时，删除此次写到一半的目标文件。
.DELETE_ON_ERROR:

# all 是默认目标。直接运行 make 会构建磁盘镜像。
all: $(DISK_IMAGE)

# 列出的每个 .bin 都依赖同名 .asm，两个 `%` 匹配同一文件名。
$(SECTOR_IMAGES): $(VERSION_DIR)/%.bin: $(VERSION_DIR)/%.asm
# 命令行以 Tab 开头。`$<` 是源文件，`$@` 是目标。`-f bin` 生成原始字节，`-o` 指定输出文件。
	"$(NASM)" -f bin "$<" -o "$@"

# 二进制文件或拼接顺序更新时，重新生成镜像。
$(DISK_IMAGE): $(SECTOR_IMAGES) $(IMAGE_CONFIG)
# `-NoProfile` 跳过 PowerShell 用户配置，`-Command` 执行后面引号中的代码。
# make 的 foreach 按顺序为每个二进制文件生成一条 ReadAllBytes 调用。
# PowerShell 用 @() 收集全部字节，转为 [byte[]] 后一次写入目标 `$@`，遇到错误就停止。
	powershell.exe -NoProfile -Command "Set-Variable -Name ErrorActionPreference -Value Stop; [IO.File]::WriteAllBytes('$@', [byte[]]@($(foreach image,$(SECTOR_IMAGES),[IO.File]::ReadAllBytes('$(image)');)))"

# 执行 make run 会先检查磁盘镜像是否需要构建，再启动 QEMU。
run: $(DISK_IMAGE)
# `$<` 是磁盘镜像路径。`format=raw` 按原始字节读取，`if=ide` 把镜像接成虚拟机的 IDE 硬盘。
	"$(QEMU)" $(QEMU_FLAGS) -drive "file=$<,format=raw,if=ide"
