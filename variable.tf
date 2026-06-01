variable "vpc_cidr" {
    type = string
}

variable "project" {
    type = string
}

variable "environment" {
    type = string
}

variable "public_subnet_cidrs" {
    type = list

}

variable "private_subnet_cidrs" {
    type = list

}

variable "database_subnet_cidrs" {
    type = list
}

variable "is_peering_required" {
    type = bool
    default = true
}