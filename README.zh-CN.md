# BioPack

[一图看懂](https://welyt.github.io/biopack/guide-zh.svg) · [使用文档](https://welyt.github.io/biopack/) · [下载](https://github.com/welyt/biopack/releases/latest) · [English](README.md)

BioPack 无损压缩 FASTQ 和 BAM。下面用一份 WGS 数据演示归档、分析和恢复。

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

**BWA 可以沿用原命令和文件路径。** [启用原路径读取](https://welyt.github.io/biopack/lifecycle.html#bwa)后，无需手动解压双端 FASTQ。WGS 抽样测试中，归档前后的比对记录完全一致。

```bash
bwa mem -t 8 ref.fa raw/R1.fastq.gz raw/R2.fastq.gz
```

使用联合归档或不支持直接读取的工具时，请先恢复所需文件。

## <img src="docs/shield.svg" width="38" height="38" align="absmiddle" alt=""> 能否完整无损恢复，长期保存是否可靠？

**恢复后的数据与原始内容逐字节一致。** 本次核对覆盖双端 FASTQ 和 BAM 的完整解压内容。若交付要求原压缩文件的校验值也一致，请保留原件。

**长期保存**请另存备份，保留恢复程序并定期试恢复。有参归档还要保留完全匹配的参考。[查看交接与验收步骤](https://welyt.github.io/biopack/lifecycle.html#handoff)

## 快速开始

Linux x86-64。安装脚本核对程序的 SHA-256，默认不改 Bash 配置。如需沿用原路径运行 BWA，将下面的 `bash install.sh` 换成 `source ./install.sh --views`，再按[示例](https://welyt.github.io/biopack/lifecycle.html#bwa)归档。

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh
bash install.sh
export PATH="$HOME/.local/bin:$PATH"
```

先用一对 WGS 文件试压，核对后恢复到新目录。

```bash
biopack pack R1.fastq.gz R2.fastq.gz -l 1 -b 32 -o wgs.bp -t 8
biopack verify wgs.bp --against R1.fastq.gz --against R2.fastq.gz -t 8
biopack unpack wgs.bp -o restored/ -t 8
```

[与其他压缩工具对比](https://welyt.github.io/biopack/#data) · [WGS 实测](https://welyt.github.io/biopack/wgs.html) · [批量归档与恢复](https://welyt.github.io/biopack/lifecycle.html#views) · [发布记录](https://github.com/welyt/biopack/releases)

## 许可与支持

[Apache 2.0](LICENSE) · [问题反馈](https://github.com/welyt/biopack/issues) · [部署支持](mailto:weliuyuting@qq.com)
