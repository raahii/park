## Summary

- [deleted_atにインデックスを雑に貼ったら本番DBが死んだ](https://zenn.dev/ukkyon/articles/mysql-deleted-at-index-optimizer-trap)
- [MySQLオプティマイザのインデックス選択を平均グループサイズから理解する](http://raahii.me/posts/mysql-optimizer-index-selection-average-group-size/)

## How to

```console
$ docker-compose up -d
$ mysql -uroot -ppass -h127.0.0.1 -P3306
```

## Example

```sql
SELECT
  i.index_name,
  i.stat_name,
  i.stat_description,
  t.n_rows,
  i.stat_value AS n_diff,
  ROUND(t.n_rows / i.stat_value, 2) AS avg_group_size
FROM mysql.innodb_table_stats t
INNER JOIN mysql.innodb_index_stats i
  ON t.database_name = i.database_name
  AND t.table_name = i.table_name
WHERE t.table_name = 'tickets'
  AND i.index_name = 'idx_tickets_assignee_deleted_priority'
  AND i.stat_name LIKE 'n_diff_pfx%'
ORDER BY i.stat_name;
```

```
+---------------------------------------+--------------+------------------------------------+--------+---------+----------------+
| index_name                            | stat_name    | stat_description                   | n_rows | n_diff  | avg_group_size |
+---------------------------------------+--------------+------------------------------------+--------+---------+----------------+
| idx_tickets_assignee_deleted_priority | n_diff_pfx01 | assignee_id                        | 980970 |    2070 |         473.90 |
| idx_tickets_assignee_deleted_priority | n_diff_pfx02 | assignee_id,deleted_at             | 980970 |  489467 |           2.00 |
| idx_tickets_assignee_deleted_priority | n_diff_pfx03 | assignee_id,deleted_at,priority    | 980970 |  514635 |           1.91 |
| idx_tickets_assignee_deleted_priority | n_diff_pfx04 | assignee_id,deleted_at,priority,id | 980970 | 1004822 |           0.98 |
+---------------------------------------+--------------+------------------------------------+--------+---------+----------------+
```
