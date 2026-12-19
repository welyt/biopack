# BioPack

[一图看懂](https://welyt.github.io/biopack/guide-zh.svg) · [使用文档](https://welyt.github.io/biopack/) · [下载](https://github.com/welyt/biopack/releases/latest) · [English](README.md)

BioPack 无损压缩 FASTQ 和 BAM。我们用一份人类 WGS 的 800 万对读段和对应的 BAM 做了测试。

## <img src="docs/archive.svg" width="38" height="38" align="absmiddle" alt=""> 已经压缩的 FASTQ.gz 还能节省多少空间？

![FASTQ.gz 无参节省 65%，有参节省 83%](docs/wgs-zh.svg)

<details>
<summary>BAM 和联合归档能省多少？</summary>

| 节省比例 | 无参 | 有参 |
|---|---:|---:|
| FASTQ.gz | 65% | 83% |
| BAM | 48% | 80% |
| 两者合存 | 72% | 89% |

`pack --bundle` 可复用 FASTQ.gz + BAM 共有的读段。这份 WGS 有参联合归档比分开压缩再省 **38%**。

</details>

[实测条件](https://welyt.github.io/biopack/wgs.html) · 输入由 `gzip -1` 生成，未计共享参考和索引。结果因样本而异。

## <img src="docs/shell.svg" width="38" height="38" align="absmiddle" alt=""> 归档后能否继续使用现有分析流程？

**支持的工具可以沿用原命令和文件路径。** 为这对 FASTQ [配置 Bash 读取](https://welyt.github.io/biopack/lifecycle.html#views) 后，我们用归档前的 `zcat` 命令读完了两端，无需手动解压。

不支持直接读取的工具，可以先恢复 FASTQ.gz 或 BAM，再运行原流程。

## <img src="docs/shield.svg" width="38" height="38" align="absmiddle" alt=""> 能否完整无损恢复，长期保存是否可靠？

**这份 WGS 已通过无损恢复验证。** 两端 FASTQ 的读名、序列、质量值和顺序完全一致，BAM 解压后也逐字节一致。压缩文件本身的校验值可能变化。

**长期保存要有独立备份。** 请保留配套恢复程序并定期试恢复。有参归档还需保留完全匹配的参考。

## 快速开始

Linux x86-64。运行前请先检查安装脚本。脚本会核对程序的 SHA-256。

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

[与其他压缩工具对比](https://welyt.github.io/biopack/#data) ·
[WGS 实测](https://welyt.github.io/biopack/wgs.html) · [批量归档与恢复](https://welyt.github.io/biopack/lifecycle.html#views) ·
[发布记录](https://github.com/welyt/biopack/releases)

## 许可与支持

[Apache 2.0](LICENSE) · [问题反馈](https://github.com/welyt/biopack/issues) ·
[部署支持](mailto:weliuyuting@qq.com)
