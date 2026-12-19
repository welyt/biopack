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

**BWA 等分析工具可以沿用原命令和文件路径。** [启用原路径读取](https://welyt.github.io/biopack/lifecycle.html#bwa)后，无需手动解压双端 FASTQ。在 WGS 抽样测试中，归档前后 BWA 输出的比对记录完全一致。

```bash
bwa mem -t 8 ref.fa raw/R1.fastq.gz raw/R2.fastq.gz
```

[联合归档与其他工具](https://welyt.github.io/biopack/lifecycle.html#run) · 用 `biopack-run` 自动准备所选输入，运行结束后清理临时副本。

## <img src="docs/shield.svg" width="38" height="38" align="absmiddle" alt=""> 能否完整无损恢复，长期保存是否可靠？

**日常分析，数据无损。** 常规归档恢复后，双端 FASTQ 和 BAM 的完整解压内容逐字节一致。

**原件交付，校验值不变。** 选择[原件归档](https://welyt.github.io/biopack/lifecycle.html#exact)，可逐字节还原 FASTQ.gz 和 BAM 文件本身。WGS 抽样实测，三个文件离线恢复后的 SHA-256 全部一致。

**长期保存，可离线恢复。** [独立恢复程序](https://welyt.github.io/biopack/lifecycle.html#handoff)可随归档交付。有参归档请一并保存匹配的参考。

## 快速开始

Linux x86-64。在 Bash 中运行一次即可安装并启用原路径读取。脚本会核对程序的 SHA-256，在 `~/.bashrc` 中添加一行，当前终端立即生效。

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh && source ./install.sh
```

先用一对 WGS 文件试压，核对后恢复到新目录。

```bash
biopack pack R1.fastq.gz R2.fastq.gz -l 1 -b 32 -o wgs.bp -t 8
biopack verify wgs.bp --against R1.fastq.gz --against R2.fastq.gz -t 8
biopack unpack wgs.bp -o restored/ -t 8
```

[与其他压缩工具对比](https://welyt.github.io/biopack/#data) · [WGS 实测](https://welyt.github.io/biopack/wgs.html) · [批量归档与恢复](https://welyt.github.io/biopack/lifecycle.html#views) · [发布记录](https://github.com/welyt/biopack/releases)

## 许可与支持

[企业授权询价](mailto:weliuyuting@qq.com) · [问题反馈](https://github.com/welyt/biopack/issues) · [许可](LICENSE)
