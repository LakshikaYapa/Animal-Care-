variable "location" {
  description = "Azure region"
  type        = string
  default     = "malaysiawest"
}

variable "resource_group_name" {
  type    = string
  default = "pawcare-tf-rg"
}

variable "vm_name" {
  type    = string
  default = "pawcare-vm"
}

variable "vm_size" {
  type    = string
  default = "Standard_D2_v2_Promo"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for the Azure VM"
  type        = string
  default     = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCyKsit+1Cw2irXunfWG62RgGS5gJvUMWVUMdgrlOL33rc8p+vLkIWrcTGB4uJ4Cknhhrja4ltpmYlqyqQ2ZQ4M1waBYWXLaiojwTGlnlo5hLZp362X3W99TcTY5v9S0NwZhSRtTeBIEXoRnrBpAbu1DIFss/hzPWq8uSESWTxJEYZ02PMECXsiZnFQjK776w5IPDgWKsQyHWoW67MqpBBspCHTKEzthnYLV5VYFPHHkdoi5Z/Pt4v4ZX1C000TiEZn2/wxNlvw4VOPShqK1+Dra+MoOQ2g7AK+jJy1EVEfC80pr6UkdNYJA7jJJ/W/faso9AJaYp796adL2YHmNjG6zNLXjNwJQwo7GRFeZTHIukBquFPdtrybzaD4LdMlJo51tZOo16pDa0IlobEczYXUXbpWxS0+39lDEFqW0Z4W/DF7I7TtxkCcEgsNHxGDpObCvVUc2xhxCGqKxUP9bo16rm4dBg2RSrIIjlKt5+6IK1V7FAVBljp1SNi4u2ZWdF8UbC8vAvwFKT3JAKaMJxspuamOlPA4FoQ0P9FLHBEeGeXn985aFejeGnt0IsJndgeUNpYmdafqdYx86fdgUJaVzVkc/j1UYN9Y1LVC2p3dgRfnjc9rkr1ogbShnrpcWFaJAmUGBq3r5VMJ2aTrwLbkQKUPyFNkf4knFb2ZuI4feQ== user@cct130"
}
