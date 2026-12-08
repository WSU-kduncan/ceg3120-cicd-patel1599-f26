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

#### Links Used
1. [Docker Image & Container Help](https://docs.docker.com/build/concepts/dockerfile)
2. [Building, Tagging and publishing a dockerfile image](https://docs.docker.com/get-started/docker-concepts/building-images/build-tag-and-publish-an-image/)

### Part 2
#### Configuring a webhook Listener on EC2 Instance
- Install using `sudo apt-get install webhook`
- Can see installation by running `which webhook`
- Created a webhook definition file called hooks.json
- Once the file is made, go on github and go to Webhooks in setting, then file out the URL to match the IP that we are using, the ID and the secret listed in the hooks file. `http://184.197.12.161:9000/hooks/refresh-container`
1. The hook activates when a github workflow is initiated, `git tag v1.2.0`, then `git push origin v1.2.0` 
    - This part must be followed as the hook and service files will not start. 
2. It checks and makes sure that the secret stored on github matches the secret encrypted on the file. 
3. It also checks if the workflow is completed.
4. Finally it runs the refresh script to pull a new docker image. 
- You can see logs by running `sudo journalctl -u webhook -f`
- We can also run docker ps to see the runnning containers. 
- [hooks.json](deployment/hooks.json)

#### Configure a webhook Service on EC2 Instance
- The webhook service runs from the ubuntu user and starts the listerer file on port 9000
- Enable the service using `sudo systemctl enable webhook`
- Start the service using `sudo systemctl start webhook`
- You can see logs by running `sudo journalctl -u webhook -f`
- We can also run docker ps to see the runnning containers. 
- [Webhook Servi3ce File](deployment/refresh.sh)

#### Links Used
1. [Webhook Service](https://sixohthree.com/blog/2025/webhooks-as-systemd-service/)
2. [CI/CD with Wehbooks](https://hub.analythium.io/docs/shinyproxy-webhook/)
3. [Hook File examples](https://github.com/adnanh/webhook/blob/master/docs/Hook-Examples.md)
4. [Hook Properties](https://github.com/adnanh/webhook/blob/master/docs/Hook-Definition.md)
5. [Webhook commands](https://github.com/adnanh/webhook/blob/master/docs/Webhook-Parameters.md)
6. [Tutorial For Github Webhooks](https://www.youtube.com/watch?v=C_b773aUjpc)
    - This one uses a pre-configured api but it helps understand how to start off. 

### Part 3
#### Configuring a GitHub Webhook
1. The first step is to go on Github > Repo Settings > webhooks
2. Create a new webhook using the IP address, port 9000 and Hook ID found in the config file. 
3. Uses this URL `http://184.197.12.161:9000/hooks/refresh-container`
4. Enter the same shared secret on the config file
5. Select it so only so when a workflow is triggered the event will run. 
- I selected a workflow_run so it sends a payload evverytime the Github actions workflow finishes.
- I chose the workflow instead of push because I need the docker image to finish building before the EC2 pulls it. 
- Verifying: 
    - On Github go to Webhooks again and you should see a successful run
    - You can see logs by running `sudo journalctl -u webhook -f`
    - Can also make a change to your application and have the trigger the workflow and see if your changes got pushed to the docker image. 

#### GitHub Webhooks vs. DockerHub Webhooks
- Github
    - A Github Webhook sends a payload when a Github event occurs
    - The server verifies by comparing the secret in your hooks.json file and the secret on your github
- Docker 
    - Docker sends a payload when a new image is pushed to a Docker repo
- I would use GitHub Webhook for this project because GitHub Actions already builds and pushes the Docker image. The workflow_run event lets the EC2 instance wait until the workflow finishes successfully before pulling the latest image.

#### Links Used
1. [DockerHub Webhooks](https://docs.docker.com/docker-hub/repos/manage/webhooks/)
2. [GitHub Webhooks](https://docs.github.com/en/webhooks/using-webhooks/creating-webhooks)

### Part 4
#### Continuous Deployment Project Overview
- The goal of this projct is to update the website running on AWS when a new docker image is pushed to Dockerhub
- Tools Used:
    - Github and Github Actions: Stores project and builds/pushes the docker image to dockerhub
    - DockerHub: Stores the image
    - AWS: Hosts the website and runs the container
    - Webhook: Works when a workflow is completed.
- Project Diagram
    - ![FlowChart](images/Flowmap.png)
    - Website Used [Lucid Charts](https://lucid.app/)
#### Testing and Proof
- 1. Instance and Security Group
    - ![Running EC2](images/EC2.png)
    - ![Security Group](images/SG.png)
- 2. Docker without sudo
    - ![DockerOnAws](images/DockerOnAWS.png)
- 3. Site for my Image (docker ps included above)
    - ![Running Website](images/RunningWebsite.png)
- 4. Refresh Script
    - ![Refresh Script](images/Refresh.png)
- 5. Restart behavior 
    - ![Restart Behavior](images/Restart.png)
- 6. Hook loaded
    - ![Hook Loaded](images/HookLoaded.png)
- 7. Service 
    - ![Service](images/Service.png)
- 8. Payload Delivery
    - ![Payload](images/NewDel.png)
    - ![Payload Log](images/NewDelLog.png)
- 9. Negative test 
    - ![Negative](images/Negative.png)
- 10. End to end (Updated it to say Wright State)
    - ![Updated Website](images/UpdatedWebsite.png)
    - ![Docker ps](images/UpdatedDockerPS.png)