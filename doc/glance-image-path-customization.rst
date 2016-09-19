.. glance-image-path-customization:

================
Using shared storage for the glance images
================

In multiple controllers HA environment, there are multiple glance-api running
nodes, so the images backend storage should be a shared path (e.g., NFS path).

Here are the steps to using shared storage path for glance images:

Before kolla deployment, first, mount a remote server path to local-path of
host with NFS (e.g., mount -t nfs 10.0.0.1/glance /glance), then, uncomment
and modify glance_base_path in global.yml with local-path value (e.g., 
glance_base_path: "/glance").

After deployment, you should ensure that mounting always works before docker
started. As a suggestion, the mount item should be added to /etc/fstab.

If you don't need a shared storage, you could keep the glance_base_path
commented.

Using shared storage for nova state path (mainly for instance booting disks)
can use this mechanism also, the only diffrence is uncomment and modify 
nova_state_path in global.yml with local-path.