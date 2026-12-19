#Application Load Balancer: the only public entry point
#------------------------------------------------------

resource "aws_lb" "this" {
  #checkov:skip=CKV2_AWS_20:No domain or ACM certificate yet, there is no HTTP Listner to redirect to. Production enhancemnt.
  name               = "${var.name_prefix}-alb"
  load_balancer_type = "application"
  internal           = false #internet-facing
  subnets            = var.public_subnet_ids
  security_groups    = [var.alb_sg_id]



  #Reject malformed HTTP headers (protects against request smugglling)
  drop_invalid_header_fields = true

  tags = merge(var.tags, { Name = "${var.name_prefix}-alb" })
}

#Target Group: The set of app instances the ALB sends traffic to 
resource "aws_lb_target_group" "app" {
  # checkov:skip=CKV_AWS_378:Traffic from the ALB to instances stays inside the VPC, between private secruity groups. TLS would terminate at the ALB once HTTPS is added.
  name        = "${var.name_prefix}-tg"
  port        = var.app_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  #How long to keep sending in-flight requests to an instance thats being rmemoved 
  # 30s instead of the default 300s keep deployed and destroys fast
  deregistration_delay = 30


  health_check {
    path                = var.health_check_path
    matcher             = "200"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2 # 2 passes in a row = healthy 
    unhealthy_threshold = 2 #2 failures in a row = unhealthy 
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-tg" })

}

#Listener on port 80, forward requests to the target group
# Production would add a 443 listener with an ACM Certificate.
# and turn this into a redirect from HTTP to HTTPS.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn

  }

  tags = var.tags
}
