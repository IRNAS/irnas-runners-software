# Docker compose vs. Kubernoodles comparison

|                       | Docker Compose                                                                                                                                                                                             | Kubernoodles                                                                                  |
| :-------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------- |
| **Setup**             | Easy to setup                                                                                                                                                                                              | Harder to setup, requires some knowledge of kubernetes, pods and helm configurations          |
| **Performance**       | Very performant on a powerful machine, requires a powerful machine to make the most of it                                                                                                                  | -\|\|-                                                                                        |
| **Storage options**   | Persistent storage inside docker containers. Always-on docker containers require a lot of storage space - several NCS versions can be installed at the same time (size for one is ~7.2GB of virtual memory) | No persistent storage, mitigating some of the vulnerabilities, reducing storage requirements  |
| **Caching**           | No caching, as the docker containers are always on - faster operation                                                                                                                                      | Cache takes a while to download, see table below for comparison                               |
| **Number of runners** | Pre-configured fixed number of runners                                                                                                                                                                     | Ephemeral runners, can be scaled up and down depending on the load, up to some maximum number |
| **Security**          | Less secure, as the docker containers are always on                                                                                                                                                        | More secure, as the runners are ephemeral and are deleted after each run                      |

## Comparison of action run times of cached, non-cached and ephemeral runners

|                                  | Docker      | Kubernetes  |
| -------------------------------- | ----------- | ----------- |
| **First Time Run Without Cache** | 23 min 44 s | 18 min 40 s |
| **Cached**                       | 4 min       | 4 min 17 s  |
| **Persistent**                   | 1 min 29 s  | /           |

## Findings

- Persistent docker containers appear to be the way to go forward, as the build times are
  drastically reduced.
- Persistent docker containers pose a challenge in terms of storage requirements, as the containers
  are always on and require a lot of storage space. The idea is to periodically clear the containers
  when a certain number of NCS versions is installed.
- In regards to security, both methods seem to be equally secure, as they both run on our local
  server.
- We see better performance on self-hosted docker containers as opposed to ephemeral kubernetes
  runners.
- The benefit of auto-scaling kubernetes runners would show in cases where many developers are
  simultaneously pushing new builds to the GitHub repository frequently, waiting for the runners to
  be free and start processing the actions.
