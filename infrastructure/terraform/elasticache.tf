# Redis Subnet Group
resource "aws_elasticache_subnet_group" "default" {
  name       = "${var.environment}-redis-subnet-group"
  subnet_ids = aws_subnet.private[*].id
}

# Redis Replication Group (Cluster Mode Disabled for simple primary/replica,
# or Enabled for sharding. Task asks for "Redis Cluster: 2 nodes for failover".
# This usually means a Primary + Replica (Replication Group), not necessarily sharded cluster mode.
# We will use num_node_groups = 1 and replicas_per_node_group = 1 for Primary + 1 Replica = 2 nodes total.)

resource "aws_elasticache_replication_group" "default" {
  replication_group_id       = "${var.environment}-rappit-redis"
  description                = "Rappit Redis Cluster"
  node_type                  = var.redis_node_type # cache.t4g.medium
  port                       = 6379
  parameter_group_name       = "default.redis7.cluster.on" # Cluster mode enabled
  automatic_failover_enabled = true

  subnet_group_name          = aws_elasticache_subnet_group.default.name
  security_group_ids         = [aws_security_group.redis.id]

  num_node_groups         = 1
  replicas_per_node_group = 1 # 1 Primary + 1 Replica = 2 Nodes

  tags = {
    Name = "${var.environment}-rappit-redis"
  }
}
