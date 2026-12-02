#!/bin/bash

docker stop aws-lb
docker rm aws-lb
docker pull apatel1406/aws-lb:latest
docker run -d --restart unless-stopped -p 80:80 --name aws-lb apatel1406/aws-lb:latest