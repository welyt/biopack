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

**BWA 等分析工具可以沿用原命令和文件路径。** 默认安装后，运行 [`biopack pack raw/`](https://welyt.github.io/biopack/lifecycle.html#bwa) 即可从原路径读取双端 FASTQ。WGS 抽样实测，归档前后 BWA 比对记录完全一致。

```bash
bwa mem -t 8 ref.fa raw/R1.fastq.gz raw/R2.fastq.gz
```

[联合归档与其他工具](https://welyt.github.io/biopack/lifecycle.html#run) · `biopack-run` 可按需流式读取或自动准备临时文件。

## <img src="docs/shield.svg" width="38" height="38" align="absmiddle" alt=""> 能否完整无损恢复，长期保存是否可靠？

**日常分析，数据无损。** 常规归档恢复后，双端 FASTQ 和 BAM 的完整解压内容逐字节一致。

**先验证，再释放空间。** 目录归档默认保留原件，可[用一条命令回滚](https://welyt.github.io/biopack/lifecycle.html#exact)。确认独立备份可用后，再用 `release-originals` 释放原件空间。

**长期保存，可离线恢复。** [独立恢复程序](https://welyt.github.io/biopack/lifecycle.html#handoff)可随归档交付。有参归档请一并保存匹配的参考。

## 快速开始

Linux x86-64。默认安装[按物种自动选择参考。默认安装人类 T2T，其他物种可能按需下载。](https://welyt.github.io/biopack/lifecycle.html#genomes)。在 Bash 中运行一次即可安装并启用原路径读取。脚本会核对程序的 SHA-256，在 `~/.bashrc` 中添加一行，当前终端立即生效。

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh && source ./install.sh
```

先用一对 WGS 文件试压，核对后恢复到新目录。

```bash
biopack pack R1.fastq.gz R2.fastq.gz -l 1 -b 32 -o wgs.bp -t 8
biopack verify wgs.bp --against R1.fastq.gz --against R2.fastq.gz -t 8
biopack unpack wgs.bp -o restored/ -t 8
```

多样本项目可用 `biopack pack project/ --slurm` 交给集群调度。[查看并发设置与参考要求](https://welyt.github.io/biopack/lifecycle.html#cluster)

[与其他压缩工具对比](https://welyt.github.io/biopack/#data) · [WGS 实测](https://welyt.github.io/biopack/wgs.html) · [批量归档与恢复](https://welyt.github.io/biopack/lifecycle.html#views) · [发布记录](https://github.com/welyt/biopack/releases)

## 许可与支持
非商业科研和教学免费。企业试用须书面确认，生产使用须取得商业许可。已有归档可永久免费校验和恢复。历史版本沿用原许可。

[企业授权询价](mailto:weliuyuting@qq.com) · [问题反馈](https://github.com/welyt/biopack/issues) · [许可](LICENSE)
