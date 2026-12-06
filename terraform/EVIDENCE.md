# Evidence of a real run

Run on 2026-12-06 in `eu-north-1` (see the Region section in the README). My IP is shown as `<my-ip>`.

## 1. `terraform plan` and `terraform apply`

```
Plan: 5 to add, 0 to change, 0 to destroy.
...
tls_private_key.ssh_key: Creation complete
aws_security_group.builder: Creation complete [id=sg-08808938e65fd986f]
aws_key_pair.builder_key: Creation complete [id=builder-key]
local_file.private_key: Creation complete
aws_instance.builder: Creation complete after 14s [id=i-06933e6aa28c98e81]

Apply complete! Resources: 5 added, 0 changed, 0 destroyed.

Outputs:
allowed_cidr         = "<my-ip>/32"
public_ip            = "<instance-ip>"
security_group_id    = "sg-08808938e65fd986f"
ssh_command          = <sensitive>
ssh_key_name         = "builder-key"
ssh_private_key_path = <sensitive>
```

## 2. SSH with the generated key

```
$ ssh -i builder_key.pem ec2-user@<instance-ip> "cat /etc/os-release | head -2; uname -m"
NAME="Amazon Linux"
VERSION="2023"
x86_64
```

## 3. Docker and Docker Compose, installed manually over SSH

```
### 1. Update the package manager
### 2. Install Docker and make sure it is running
Created symlink /etc/systemd/system/multi-user.target.wants/docker.service -> /usr/lib/systemd/system/docker.service.
docker service: active, enabled at boot: enabled
### 3. Install Docker Compose (CLI plugin)
### 4. Let ec2-user run docker without sudo
uid=1000(ec2-user) gid=1000(ec2-user) groups=1000(ec2-user),4(adm),10(wheel),190(systemd-journal),993(docker)
### 5. Versions
Docker version 25.0.14, build 0bab007
Docker Compose version v5.8.1
```

New login, without sudo:

```
$ id -nG | tr ' ' '\n' | grep -x docker
docker
$ docker --version
Docker version 25.0.14, build 0bab007
$ docker compose version
Docker Compose version v5.8.1
```

## 4. Application port reachable from my computer

```
$ docker run -d --name web -p 80:80 nginx:alpine
$ docker ps
NAMES     IMAGE          PORTS
web       nginx:alpine   0.0.0.0:80->80/tcp, :::80->80/tcp

(from my computer)
StatusCode : 200
Server     : nginx/1.31.10
```

## 5. Security group validation

```
$ aws ec2 describe-security-groups --group-ids sg-08808938e65fd986f
Name: builder-sg
Inbound:  tcp 80  from <my-ip>/32
          tcp 22  from <my-ip>/32
Outbound: all traffic to 0.0.0.0/0

Inbound rules open to 0.0.0.0/0: 0
```

## 6. Instance

```
Name: builder   Type: t3.micro   State: running   AZ: eu-north-1a
```

## 7. The application running on the instance

The nginx test container was replaced by the application image built by the Jenkins pipeline:

```
$ docker rm -f web
$ docker run -d --name onboardflow --restart unless-stopped -p 80:8000 vshalom/onboardflow:18
$ docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Ports}}\t{{.Status}}"
NAMES         IMAGE                    PORTS                                   STATUS
onboardflow   vshalom/onboardflow:18   0.0.0.0:80->8000/tcp, :::80->8000/tcp   Up 5 seconds
```

From my computer (the only address the security group allows):

```
$ curl -o /dev/null -w "%{http_code}" http://<instance-ip>/
200            -> page "Sample Counters"
$ curl -o /dev/null -w "%{http_code}" http://<instance-ip>/metrics
200            -> Prometheus metrics (http_requests_total, python_info, ...)
```

Inbound rules open to 0.0.0.0/0 after the deployment: 0.
