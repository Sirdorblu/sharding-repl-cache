#!/bin/bash

sleep 10

docker compose exec -T config-svr mongosh --port 27019 --quiet <<EOF
rs.initiate({
  _id: "config-rs",
  configsvr: true,
  members: [
    { _id: 0, host: "config-svr:27019" }
  ]
})
EOF

echo "### Init Shard 1 Replica Set ###"
docker compose exec -T shard1-1 mongosh --port 27018 --quiet <<EOF
rs.initiate({
  _id: "shard1-rs",
  members: [
    { _id: 0, host: "shard1-1:27018" },
    { _id: 1, host: "shard1-2:27018" },
    { _id: 2, host: "shard1-3:27018" }
  ]
})
EOF

echo "### Init Shard 2 Replica Set ###"
docker compose exec -T shard2-1 mongosh --port 27019 --quiet <<EOF
rs.initiate({
  _id: "shard2-rs",
  members: [
    { _id: 0, host: "shard2-1:27019" },
    { _id: 1, host: "shard2-2:27019" },
    { _id: 2, host: "shard2-3:27019" }
  ]
})
EOF

sleep 15

docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
sh.addShard("shard1-rs/shard1-1:27018,shard1-2:27018,shard1-3:27018")
sh.addShard("shard2-rs/shard2-1:27019,shard2-2:27019,shard2-3:27019")
EOF

docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
use somedb
sh.enableSharding("somedb")
sh.shardCollection("somedb.helloDoc", { "name": "hashed" }) 
EOF

docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
use somedb
for(var i = 0; i < 1000; i++) db.helloDoc.insertOne({age:i, name:"user"+i})
EOF

