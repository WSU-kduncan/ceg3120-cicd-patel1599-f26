# Project 7 - CD
### Part 1
#### EC2 Instance Details
- AMI = Ubuntu 26.04.1
- Instance Type = t2.medium
- Volume Size = 30 Gib
- Security Group:
    - SSH from Home IP and WSU
    - HTTP from anywhere
    - Webhook from webhook IPs and home IP, port 9000

#### Docker Setup
- Installing Docker on instance
    1. SSH to instance 
    2. `sudo apt update`
    3. `sudo apt install docker.io -y`
    4. `sudo systemctl start docker`
    5. `sudo systemctl enable docker`
- Everytime we want to run docker we have to use sudo, since our user isn't added to the docker group. 
- Add ubuntu to docker `sudo usermod -aG docker ubuntu`

#### Testing on EC2 Instance
- Pulling a docker image: `docker pull apatel1406/aws-lb:latest`
- How to run the container: `docker run -d --name aws-lb -p 80:80 apatel1406/aws-lb:latest`
- `-d` runs the container in the background and `-it` runs it in the on the frontend. 
- Verified by running the website stored inside the image. 

#### Scripting Container Application Refresh
- The refresh.sh script stops and removes the existing container, pulls the latest dockerhub image, and starts a new container.
- Check if the container is running after we run the script in the terminal. 
- [Link to refresh.sh](deployment/refresh.sh)

### Part 2
#### Configuring a webhook Listener on EC2 Instance
#### Configure a webhook Service on EC2 Instance
#### Links Used