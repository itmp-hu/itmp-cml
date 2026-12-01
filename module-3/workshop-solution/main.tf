terraform {
  required_providers {
    cml2 = {
      source  = "registry.terraform.io/ciscodevnet/cml2"
    }
  }
}

provider "cml2" {
  address     = "https://192.168.122.5"
  username    = "admin"
  password    = "Cisco123"
  skip_verify = true
} 

resource "cml2_lab" "mylab" {
  title = "My 1st terraform"
  description = "this is made by Terraform"
}

resource "cml2_node" "ext" {
  lab_id         = cml2_lab.mylab.id
  nodedefinition = "external_connector"
  label          = "Internet"
  configuration  = "bridge0"
  x = 200
  y = 150
}

resource "cml2_node" "pc1" {
  lab_id         = cml2_lab.mylab.id
  label          = "PC1"
  nodedefinition = "alpine"
  x = 250
  y = 150
}

resource "cml2_node" "r1" {
  lab_id         = cml2_lab.mylab.id
  label          = "R1"
  nodedefinition = "iol-xe-serial-4eth"
  x = 250
  y = 300
}


resource "cml2_link" "l1" {
  lab_id = cml2_lab.mylab.id
  node_a = cml2_node.ext.id
  node_b = cml2_node.r1.id
} 

resource "cml2_link" "l2" {
  lab_id = cml2_lab.mylab.id
  node_a = cml2_node.pc1.id
  node_b = cml2_node.r1.id
} 

resource "cml2_lifecycle" "indit" {
  lab_id = cml2_lab.mylab.id
  state = "STARTED"
  depends_on = [
    cml2_node.ext,
    cml2_node.r1,
    cml2_node.pc1,
    cml2_link.l1,
    cml2_link.l2
  ]
} 

