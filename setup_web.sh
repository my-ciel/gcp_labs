#!/bin/bash

# 1. Cleanup existing service and configuration
echo "Step 1: Cleaning up existing myweb service and configuration..."
sudo systemctl stop myweb 2>/dev/null || true
sudo systemctl disable myweb 2>/dev/null || true
sudo rm -f /etc/systemd/system/myweb.service
sudo systemctl daemon-reload

# 2. Relocate web configuration files and Restart Nginx
echo "Step 2: Relocating Nginx configurations and Restart Nginx"
sudo cp -rf ~/labfiles/web/* /var/www/html/.
sudo cp -f ~/labfiles/default /etc/nginx/sites-available/.
sudo systemctl restart nginx
sudo systemctl status nginx --no-pager
sudo chmod +x ~/labfiles/myweb 

# 3. Create systemd service file
echo "Step 3: Creating systemd service file for myweb..."
sudo bash -c 'cat <<EOF > /etc/systemd/system/myweb.service
[Unit]
Description=MyWeb Stress Agent
After=network.target

[Service]
ExecStart=/home/ubuntu/labfiles/myweb
WorkingDirectory=/home/ubuntu/labfiles
Restart=always
User=ubuntu

[Install]
WantedBy=multi-user.target
EOF'

# 4. Reload daemon and enable/start service and Verify service status 
echo "Step 4: Enabling and starting myweb service and verify service status"
sudo systemctl daemon-reload
sudo systemctl enable myweb
sudo systemctl restart myweb
sudo systemctl status myweb --no-pager

echo "Setup completed successfully."
