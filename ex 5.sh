https://eu-north-1.console.aws.amazon.com/efs/

sudo apt update && sudo apt install -y nfs-common
sudo mkdir -p ~/efs

sudo mount -t nfs4 -o nfsvers=4.1,noresvport [YOUR_EFS_ID].efs.[YOUR_AWS_REGION].amazonaws.com:/ ~/efs

df -hT ~/efs

echo "Hello from AWS Elastic File System!" | sudo tee ~/efs/test.txt
cat ~/efs/test.txt
