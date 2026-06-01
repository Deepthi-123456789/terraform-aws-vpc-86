locals {
    project = var.project
    environment = var.environment
    common_name_suffix = "${var.project}-${var.environment}" # roboshop-dev
    az_names = slice(data.aws_availability_zones.available.names, 0, 2 )
}