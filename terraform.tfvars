rg = {
  location = "Central India"
  name     = "Praveen-RG"
}

vnet = {
  name          = "Praveen-VNet"
  address_space = ["10.0.0.0/16"]
}

subnets = {
  appgw = {
    name             = "appgw-subnet"
    address_prefixes = ["10.0.1.0/24"]
  }
  vm = {
    name             = "vm-subnet"
    address_prefixes = ["10.0.0.0/24"]
  }
}

nsg_vm = {
  name = "vm-nsg"
  security_rules = [
    {
      name                       = "allow-http"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "80"
      source_address_prefix      = "VirtualNetwork"
      destination_address_prefix = "*"
    },
    {
      name                       = "allow-https"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "VirtualNetwork"
      destination_address_prefix = "*"
    },
    {
      name                       = "allow-ssh"
      priority                   = 120
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = "VirtualNetwork"
      destination_address_prefix = "*"
    }
  ]
}

public_ips = {
  nat = {
    name              = "nat-pip"
    sku               = "Standard"
    allocation_method = "Static"
    zones             = ["3"]
  }
  appgw = {
    name              = "appgw-pip"
    sku               = "Standard"
    allocation_method = "Static"
    zones             = ["3"]
  }
}

nat = {
  name = "Praveen-NAT"
}

vms = {
  frontend = {
    name           = "frontend-vm"
    zone           = "3"
    size           = "Standard_DC1ds_v3"
    admin_username = "praveen"
    admin_password = "ChangeMe!2345Aa"
    custom_data    = <<-EOT
      #!/bin/bash

      cd /home/praveen

      apt update -y

      apt install nginx -y
      apt install nodejs -y
      apt install npm -y
      apt install git -y

      npm install -g pm2

      git clone https://github.com/Suryaa11/Fitness_Tracker.git

      cat <<EOF > /etc/nginx/sites-available/custom
      server {
          listen 80;
          server_name _;

          location / {
              proxy_pass http://localhost:5000;

              proxy_http_version 1.1;
              proxy_set_header Upgrade \\$http_upgrade;
              proxy_set_header Connection 'upgrade';
              proxy_set_header Host \\$host;
              proxy_cache_bypass \\$http_upgrade;
          }
      }
      EOF

      ln -s /etc/nginx/sites-available/custom /etc/nginx/sites-enabled/

      rm -f /etc/nginx/sites-enabled/default

      nginx -t
      systemctl restart nginx

      cd /home/praveen/Fitness_Tracker/server

      npm install

      pm2 start app.js --name fitness-tracker

      pm2 save
      pm2 startup systemd -u praveen --hp /home/praveen
    EOT
  }
  api = {
    name           = "api-vm"
    zone           = "3"
    size           = "Standard_DC1ds_v3"
    admin_username = "praveen"
    admin_password = "ChangeMe!2345Aa"
    custom_data    = <<-EOT
      #!/bin/bash

      apt update -y
      apt install nginx -y

      echo "<h1>API SERVER</h1>" > /var/www/html/index.html
    EOT
  }
}

waf_policy = {
  name = "Praveen-WAF"
  mode = "Prevention"
}

appgw = {
  name = "Praveen-AppGW"
}

domains = {
  fitness = "fitness.printnow.space"
  organic = "organic.printnow.space"
}
