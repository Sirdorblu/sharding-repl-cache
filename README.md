# pymongo-api

## Как запустить

1.  Выполните `docker compose up -d --build`.
2.  Запустите `./scripts/mongo-init.sh`. Если у вас Windows и нет Bash, скопируйте команды из скрипта и выполните их в терминале по очереди.
3.  Зайдите на `localhost:8080`. Убедитесь, что в поле `shards` есть два ID (shard1-rs, shard2-rs).
4.  Зайдите на `localhost:8080/somedb/users`. Подождите. Обновите страницу должно загрузиться мгновенно.