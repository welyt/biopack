# BioPack

[一图看懂](https://welyt.github.io/biopack/guide-zh.svg) · [使用文档](https://welyt.github.io/biopack/) · [下载](https://github.com/welyt/biopack/releases/latest) · [English](README.md)

BioPack 是一款无损压缩 FASTQ 和 BAM 的商业软件。**学术使用免费**，企业可[免费试用 30 天](https://welyt.github.io/biopack/#trial)。

## <img src="docs/archive.svg" width="38" height="38" align="absmiddle" alt=""> 已经压缩的 FASTQ.gz 还能节省多少空间？

![FASTQ.gz 无参节省 65%，有参节省 83%](docs/wgs-zh.svg)

<details>
<summary>BAM 和联合归档能省多少？</summary>

| 节省比例 | 无参 | 有参 |
|---|---:|---:|
| FASTQ.gz | 65% | 83% |
| BAM | 48% | 80% |
| 联合归档 | 72% | 89% |

这份 WGS 的 FASTQ.gz + BAM 用 `pack --bundle` 有参联合归档，比分开归档再省 **38%**。

</details>

## <img src="docs/shell.svg" width="38" height="38" align="absmiddle" alt=""> 归档后能否继续使用现有分析流程？

**沿用原路径分析。** 普通归档保留原目录。如需只读视图，暂停读写后运行 `./biopack pack raw/ --view -o reads.bp`。

```bash
bwa mem -t 8 ref.fa raw/R1.fastq.gz raw/R2.fastq.gz
```

[工具支持范围](https://welyt.github.io/biopack/lifecycle.html#run) · 已配置的 Bash 和 Zsh 支持 bwa、samtools 等工具及常用绝对路径。若未设置 BASH_ENV，子 Bash 脚本会继承读取配置。

## <img src="docs/shield.svg" width="38" height="38" align="absmiddle" alt=""> 能否完整无损恢复，长期保存是否可靠？

**日常分析，数据无损。** 常规归档恢复后，双端 FASTQ 和 BAM 的完整解压内容逐字节一致。

**先验证，再释放空间。** 视图默认保留原件，使用 `./biopack unpack reads.bp --restore` 回滚。释放原件前请核验独立备份。

**长期保存，可离线恢复。** [独立恢复程序](https://welyt.github.io/biopack/lifecycle.html#handoff)可随归档交付。有参归档请一并保存匹配的参考。

## 快速开始

Linux x86-64。[下载 biopack](https://github.com/welyt/biopack/releases/latest/download/biopack)，核对 SHA-256。首次执行任意命令（包括 --help、--version 和批处理）会尝试安装到 ~/.local/bin，在 ~/.bashrc 添加一行，使用标准 Zsh 配置时也会更新 ~/.zshrc。带参数运行后请新开终端。用 biopack doctor 检查环境，卸载用 biopack --uninstall。 切换原路径前会检查视图组件能否启动。可在目标节点运行 biopack doctor --view，失败时仍可用普通 pack 保留原件。

```bash
chmod u+x biopack && ./biopack
```

先用一对 WGS 文件试压，核对后恢复到新目录。普通双端或多文件归档解包时，若默认目录已占用，会自动改用 .restored、.restored-2 等空闲路径。指定 -o 时仍使用指定位置。

```bash
./biopack pack R1.fastq.gz R2.fastq.gz --self-contained -l 1 -b 32 -o wgs.bp -t 8
./biopack verify wgs.bp --against R1.fastq.gz --against R2.fastq.gz -t 8
./biopack unpack wgs.bp -o restored/ -t 8
```

多样本项目可用 `./biopack pack project/ --view --slurm` 交给集群调度。[查看并发设置与参考要求](https://welyt.github.io/biopack/lifecycle.html#cluster)

[与其他压缩工具对比](https://welyt.github.io/biopack/#data) · [WGS 实测](https://welyt.github.io/biopack/wgs.html) · [批量归档与恢复](https://welyt.github.io/biopack/lifecycle.html#views) · [发布记录](https://github.com/welyt/biopack/releases)

## 许可与支持
非商业科研和教学免费。企业试用须书面确认，生产使用须取得商业许可。已有归档可永久免费校验和恢复。历史版本沿用原许可。

[企业授权询价](mailto:weliuyuting@qq.com) · [问题反馈](https://github.com/welyt/biopack/issues) · [许可](LICENSE)
