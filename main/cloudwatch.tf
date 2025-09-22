resource "aws_cloudwatch_log_group" "ecs_log_group" {
  name              = "/ecs/test-ecs-app"
  retention_in_days = 7  # optional; set based on your needs
}

resource "aws_iam_role_policy_attachment" "ecs_logs" {
  role       = aws_iam_role.ecs_task_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}
