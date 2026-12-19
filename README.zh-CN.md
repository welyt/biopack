# BioPack

[使用文档](https://welyt.github.io/biopack/) · [下载](https://github.com/welyt/biopack/releases/latest) · [English](README.md)

BioPack 是在 Linux x86-64 上本地运行的 FASTQ 压缩与 BAM 归档工具。
可以从项目归档中单独恢复一个样本，也可以启用 Bash 集成，
沿用熟悉的文件路径读取归档里的 FASTQ。

## 快速开始

先下载并检查安装脚本，再执行安装。脚本会核对程序的 SHA-256，
并将它安装到当前用户的主目录。

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh
bash install.sh
export PATH="$HOME/.local/bin:$PATH"
```

将一对 FASTQ 打包，逐端与原文件核对，再恢复到独立目录。

```bash
biopack pack R1.fastq.gz R2.fastq.gz -o reads.bp -t 8
biopack verify reads.bp --against R1.fastq.gz --against R2.fastq.gz -t 8
biopack unpack reads.bp -o restored/ -t 8
```

确认恢复成功前请保留原件。FASTQ 校验比较解压后的字节，
重新生成的 gzip 文件可能有不同的校验值。

## 如何选择参考基因组

上面的示例生成自包含归档。单独安装人类参考后，可以在打包时加上
`-r human`，由 BioPack 试压后决定是否使用参考。运行
`biopack info reads.bp --json` 查看恢复依赖。
如果归档需要参考，请保留内容完全一致的参考序列。

| 双端 FASTQ 实测 | 结果 |
| --- | ---: |
| 自动选择与较小归档一致 | 9 / 9 组 |
| 可独立恢复 | 4 组 |
| 恢复需要参考 | 5 组 |

在相同输入和 8 CPU 下，分别进行无参打包和强制有参打包，再比较完整归档。
自动选择需要额外试压，其他文库的结果可能不同。体积未计入参考和索引。

[性能数据](https://welyt.github.io/biopack/#data) ·
[批量归档与恢复](https://welyt.github.io/biopack/lifecycle.html) ·
[发布记录](https://github.com/welyt/biopack/releases)

## 许可与支持

[Apache 2.0](LICENSE) · [问题反馈](https://github.com/welyt/biopack/issues) ·
[部署支持](mailto:weliuyuting@qq.com)
