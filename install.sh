rm /usr/local/bin/php-switch-scripts -rf
rm ./php-switch-scripts/ -rf
git clone https://github.com/sunnysideup/php-switch-scripts.git
cd php-switch-scripts/
bash setup.sh
cd ..
mv php-switch-scripts/php-switch /usr/local/bin/
# allow switching wihtout sudo password
sudo install -o root -g root -m 0755 php-switch /usr/local/bin/php-switch
sudo visudo -f /etc/sudoers.d/php-switch

