# 持久化集合接口草案

建议导入名为 `collections_persistent`。以下为讨论用伪签名，未承诺 K ABI。

```text
read_version(st: PersistentStore&, ver: i64, idx: i64, out: i64&) -> i64
update_copy(st: PersistentStore&, base_ver: i64, idx: i64, val: i64, new_ver: i64&) -> i64
fork_version(st: PersistentStore&, base_ver: i64, new_ver: i64&) -> i64
diff_count(st: PersistentStore&, ver_a: i64, ver_b: i64, count: i64&) -> i64
latest_version(st: PersistentStore&) -> i64
version_count(st: PersistentStore&) -> i64
reset(st: PersistentStore&)
persistent_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 元素序列与操作，首个夹具使用「为持久化集合构造最小有效元素序列与操作，调用 update_copy。对照组覆盖空集、重复键与相同哈希」 |
| 成功 | 返回查询结果和容器状态，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。非法操作不得破坏已有元素 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
