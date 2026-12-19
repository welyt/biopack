# BioPack

[使用文档](https://welyt.github.io/biopack/) · [下载](https://github.com/welyt/biopack/releases/latest) · [English](README.md)

BioPack 无损压缩 FASTQ 和 BAM。同一份 WGS 的原始读段和比对结果里有大量重复数据。用 `pack --bundle` 指定同一样本的三份文件，就能复用这些读段。

| 保存场景 | 无参节省 | 有参节省 | 分析时怎么用 | 恢复后保留什么 |
|---|---:|---:|---|---|
| FASTQ.gz | 65% | 83% | 配置 Bash 后，`zcat` 可沿用原路径 | 双端 FASTQ 原文 |
| BAM | 48% | 80% | 恢复 BAM 供下游工具读取 | 文件头和全部记录 |
| FASTQ.gz + BAM | 72% | 89% | 可单独取回 BAM | 双端 FASTQ 原文和 BAM 解压内容 |

[同一份人类 WGS 实测](https://welyt.github.io/biopack/wgs.html) · 800 万对读段（`gzip -1`）和由它们生成的 BAM。有参联合归档比分开压缩再省 **38%**，未计共享参考和索引。结果因数据而异。

长期保存请备份配套恢复程序。有参归档还要保留匹配的参考。若需匹配原压缩文件的校验值，请保留原件。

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
[联合归档示例](https://welyt.github.io/biopack/wgs.html) · [批量归档与恢复](https://welyt.github.io/biopack/lifecycle.html#views) ·
[发布记录](https://github.com/welyt/biopack/releases)

## 许可与支持

[Apache 2.0](LICENSE) · [问题反馈](https://github.com/welyt/biopack/issues) ·
[部署支持](mailto:weliuyuting@qq.com)
