#AMI: Latest amazon Linux 2023, looked up instead of hardcoded ID.
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

#Lets insance register with SSM session manager (NO SSH NECESSARY)
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "read_db_secret" {
  count = var.enable_db_access ? 1 : 0
  statement {
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [var.db_secret_arn]
  }
}

resource "aws_iam_role_policy" "read_db_secret" {
  count = var.enable_db_access ? 1 : 0

  name   = "read-db-secret"
  role   = aws_iam_role.app.id
  policy = data.aws_iam_policy_document.read_db_secret[0].json

}

#First Launch can fail with this pause.
resource "time_sleep" "wait_for_iam" {
  depends_on = [
    aws_iam_instance_profile.app,
    aws_iam_role_policy_attachment.ssm,
    aws_iam_role_policy.read_db_secret,
  ]
  create_duration = "20s"
}
resource "aws_iam_role" "app" {
  name               = "${var.name_prefix}-app-"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = var.tags

}

#AWS managed policy with only what SSM agent needs
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.app.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
#EC2 cant use a role directly, we need to instance profile wrap
resource "aws_iam_instance_profile" "app" {
  name_prefix = "${var.name_prefix}-app-"
  role        = aws_iam_role.app.name

  tags = var.tags
}

#LAUNCH TEMPLATE! BLUEPRINT FOR INSTANCES
resource "aws_launch_template" "app" {
  name_prefix   = "${var.name_prefix}-app-"
  image_id      = data.aws_ssm_parameter.al2023.value
  instance_type = var.instance_type

  vpc_security_group_ids = [var.app_sg_id]

  iam_instance_profile {

    arn = aws_iam_instance_profile.app.arn
  }

  user_data = base64encode(templatefile("${path.module}/user_data.sh.tftpl", {
    environment = var.environment
  }))


  #IMDSv2 only, blocks credential theft through metadata service
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }
  #Encrypted gp3 root disk (cheaper and faster than gp2)
  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 8
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }
  tag_specifications {
    resource_type = "instance"
    tags          = merge(var.tags, { Name = "${var.name_prefix}-app" })
  }

  tags = var.tags

  lifecycle {
    create_before_destroy = true
  }
}

#Auto Scaling Group: Kepps right number of healthy instances running
resource "aws_autoscaling_group" "app" {
  name_prefix         = "${var.name_prefix}-app-"
  vpc_zone_identifier = var.private_subnet_ids

  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity

  #Register instances with the load balancer, (if one was passed in.)
  target_group_arns = var.target_group_arns

  #With load balancer use its health checks: they catch instances that are running but broken web server.
  #Without one, fall back to EC2 Checks
  health_check_type         = length(var.target_group_arns) > 0 ? "ELB" : "EC2"
  health_check_grace_period = 180

  launch_template {
    id      = aws_launch_template.app.id
    version = aws_launch_template.app.latest_version
  }

  #When the launch template changes, replace instances gradually
  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 50
    }
  }
  tag {
    key                 = "Name"
    value               = "${var.name_prefix}-app-asg"
    propagate_at_launch = false #instances get their tags from the launch template
  }
  depends_on = [ time_sleep.wait_for_iam ]
}

