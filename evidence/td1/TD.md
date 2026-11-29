step 1:
![alt text](image.png)
image_id=sha256:7312fa98595737958df41e20f21a2880dd9775f455c6bf76e638024dc755d20

step 2:
![alt text](image-1.png)
the port was occupied by jenkins which was running as a windows service and thus invisible from docker. I had to manually stop it before being able to access the 8080 port.
the container is running : ![alt text](image-2.png)

step 3:
![alt text](image-3.png)
![alt text](image-4.png)
![alt text](image-5.png)
![alt text](image-6.png)
we can note :
- container id : 41bfcebf17e321a4bddfe9f348d981ca6584cdc1946b937d52234981a4772133
- state : running
- process : image=nginxinc/nginx-unprivileged:1.29-alpine@sha256:8059701048a6cc7d64e8ab2812a44be70161bfa9ecfc01d69e95b8ff2a648705
- port bind : 127.0.0.1:8080->8080/tcp
- http result : the image in step 2
command that proves its running: docker inspect ..., the host binding with docker ps ..., and the docker log proves the http request succeeded

Step 4:
Prediction ID: 41bfcebf17e3
State : 
CONTAINER ID   IMAGE                                     COMMAND                  CREATED          STATUS          PORTS                      NAMES
41bfcebf17e3   nginxinc/nginx-unprivileged:1.29-alpine   "/docker-entrypoint.…"   37 minutes ago   Up 37 minutes   127.0.0.1:8080->8080/tcp   td01-web
HTTP result : ![alt text](image-7.png)docker stop td01-web

Stopping the process:
CONTAINER ID   IMAGE                                     COMMAND                  CREATED          STATUS                        PORTS     NAMES
41bfcebf17e3   nginxinc/nginx-unprivileged:1.29-alpine   "/docker-entrypoint.…"   39 minutes ago   Exited (137) 14 seconds ago             td01-web
If we try to send an http request with curl:
curl: (7) Failed to connect to 127.0.0.1 port 8080 after 0 ms: Connection refused

Restarting:
CONTAINER ID   IMAGE                                     COMMAND                  CREATED          STATUS          PORTS                      NAMES
41bfcebf17e3   nginxinc/nginx-unprivileged:1.29-alpine   "/docker-entrypoint.…"   41 minutes ago   Up 19 seconds   127.0.0.1:8080->8080/tcp   td01-web
ID is identical.

Deleting: docker stop td01-web -> docker rm td01-web
The only result with docker ps: 
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES

Recreating:
CONTAINER ID   IMAGE                                     COMMAND                  CREATED          STATUS          PORTS                      NAMES
97bfb0c29330   nginxinc/nginx-unprivileged:1.29-alpine   "/docker-entrypoint.…"   26 seconds ago   Up 25 seconds   127.0.0.1:8080->8080/tcp   td01-web
The ID has changed, http request is the same.

Step 5:
Stop & start has only turned off and back on the container, preserving it, whereas deleting it removed everything entirely, so the id changed this time. We can see that the recreated container has the same http request and image since this is based on the script.
doing docker stop td01-web stops it, and docker rm td01-web deletes it (as seen in docker desktop). Now, the http://127.0.0.1:8080 gives an error.


lists of commands:

nano scripts/td01-run.sh : to write the script
bash -n scripts/td01-run.sh : to check for mistakes
chmod -x scripts/td01-run.sh : makes the script executable
bash scripts/td01-run.sh : run the file
docker ps -a --filter "name=td01-web" : check for the container with this name & its informations
docker stop td01-web : stop the container
docker start td01-web : start the container
docker rm td01-web : delete the container
docker images : check for images on docker
curl -i http://127.0.0.1:8080/ : check for the http request on the given url
docker image inspect --format 'image_id={{.Id}}' "$NGINX_IMAGE" : inspect the given image

docker info --format 'server={{.Name}} os={{.OSType}}' : check for the version of the server and the OS used
docker version : check for current docker version

Cleanup:
![alt text](image-8.png)
nothing comes out, which means there are no error, the image is still here locally 