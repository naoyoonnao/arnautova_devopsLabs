#!/bin/bash 

echo "ec2-user:user" | sudo chpasswd

# Enable password authentication in the SSH config
sudo sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
sudo systemctl restart sshd

yum update -y 
yum install mc vim git httpd -y 
systemctl start httpd
systemctl enable httpd
