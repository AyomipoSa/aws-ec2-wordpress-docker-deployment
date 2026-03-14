# System Architecture

The system runs on an EC2 virtual machine in the cloud. I think the idea of this setup is to keep everything simple but still organized. Inside the EC2 instance, Docker is used to run the application in containers.

User (Browser)
      │
      ▼
Internet
      │
      ▼
EC2 Instance
      │
      ▼
Docker
   │        │
   ▼        ▼
WordPress  MySQL
               │
               ▼
            EBS Volume

When a user opens the website in their browser, the request goes through the internet and reaches the EC2 instance. The EC2 instance is running Docker, and Docker runs two containers. One container runs WordPress, which is the website itself. The other container runs MySQL, which stores the data for WordPress.

WordPress needs a database to store things like posts, comments, users, and settings, so I think that is why the MySQL container is used. The MySQL data is stored on an EBS volume so the data does not disappear if the container stops.

#Why an EBS Volume is Used

I think the main reason for using an EBS volume is to make sure the database data is not lost. Containers are usually temporary. So if a container is deleted or recreated, the data inside it can be lost.

Because of that, the MySQL container uses an EBS volume to store the database files. The EBS volume is separate from the container and acts like a persistent disk.

So even if the MySQL container restarts or gets recreated, the data should still be there on the volume. Without using an EBS volume, I think the database would reset every time the container is removed, which would mean losing all WordPress data like posts and user accounts.

# Security Group Ports

The EC2 instance has a security group that controls what network traffic is allowed.

Two main ports were opened.

Port 22 is opened for SSH. I think this is needed so that the server can be accessed remotely to manage it.

Port 80 is opened for HTTP so that users can access the WordPress website in a browser.

These ports are necessary for the system to work, but there could also be some risks. For example, if port 22 is open to the entire internet, someone could try to guess login credentials and access the server. So I think it might be safer to restrict SSH access to specific IP addresses.

The MySQL database port is not open publicly, which I think is good because the database should only be accessed by the application itself.

What Happens if the EC2 Instance Crashes

If the EC2 instance crashes right now, I think the website would stop working immediately because the containers are running on that machine.

However, I think not everything would be lost. The MySQL database files should still exist on the EBS volume because that storage is separate from the instance itself.

So I think it would be possible to launch another EC2 instance, attach the same EBS volume, and restart the containers.

Things that might be lost would be the running containers and any temporary data stored inside them. I am not completely sure about every detail, but I think the most important thing, which is the database data, would survive because it is stored on the EBS volume.

# Scaling the Application

Right now the system is running on a single EC2 instance, so I think it would probably only work well for a small number of users.

If the application needed to handle about 100 times more users, I think the architecture would need to change. One idea would be to run multiple servers and use a load balancer so traffic can be shared between them.

I also think the database might become a bottleneck, so it might make sense to move it to a managed database service that can scale more easily.

Another improvement could be caching or using a content delivery network so static files can be served faster.

I am not completely sure about the exact scaling solution yet, but I think the general idea would be to distribute the workload across multiple systems instead of relying on a single EC2 instance.
