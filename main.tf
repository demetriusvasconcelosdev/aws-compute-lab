module "network" {
  source = "./modules/network"
  name   = var.name
  zones  = var.zones
}
module "ecs" {
  source      = "./modules/ecs"
  name        = var.name
  region      = var.region
  services    = var.services
  vpc_id      = module.network.id
  cidr        = module.network.cidr
  private_ids = module.network.private_ids
}
module "eks" {
  source      = "./modules/eks"
  name        = var.name
  enable_eks  = var.enable_eks
  private_ids = module.network.private_ids
}
