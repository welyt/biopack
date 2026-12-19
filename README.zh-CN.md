# BioPack

[使用文档](https://welyt.github.io/biopack/) · [下载](https://github.com/welyt/biopack/releases/latest) · [English](README.md)

BioPack 在 Linux x86-64 服务器上就地压缩 FASTQ、归档 BAM。

- **磁盘快满了？** 14 组双端 FASTQ.gz 从 15.80 GB 压到 5.07 GB，无需参考基因组。
- **只重跑一个样本？** 按路径取回样本目录，省去解压整个项目的时间和临时空间。
- **不想改分析脚本？** 启用 Bash 透明读取后，支持的工具可沿原路径读取归档中的 FASTQ。
- **删原件前不放心？** 先将归档中的两端 FASTQ 与原文件解压后的内容逐字节核对。

多数测试输入用 `gzip -1` 生成。可先看[测试条件](https://welyt.github.io/biopack/#data)，再用自己的样本试压。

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

实测 9 组，自动选择均与无参和强制有参中较小的归档一致。
试压需要额外时间，结果因文库而异。

[性能数据](https://welyt.github.io/biopack/#data) ·
[批量归档与恢复](https://welyt.github.io/biopack/lifecycle.html) ·
[发布记录](https://github.com/welyt/biopack/releases)

## 许可与支持

[Apache 2.0](LICENSE) · [问题反馈](https://github.com/welyt/biopack/issues) ·
[部署支持](mailto:weliuyuting@qq.com)
