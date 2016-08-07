CRITICIAL READ ME
CRITICAL TODO: RALLY We just need to update the values for image, count and concurrency.
TODO(coolsvap) convert the json output to rst and add link here
For Developers
==============
How to login
------------
Deploy node: 172.21.8.253
Username: root
Password: cobbler

When you ssh to the deploy node, run ``tmux attach`` to join the collaborative
session.

.. note:: Please make your terminal window full screen on a separate desktop,
as everyone's session is limited to the size of the connection with smallest
display.

Using Rally
----------
[1] http://rally.readthedocs.io/en/latest/tutorial/step_0_installation.html
[2] http://rally.readthedocs.io/en/latest/tutorial/step_1_setting_up_env_and_running_benchmark_from_samples.html
[3] http://rally.readthedocs.io/en/latest/tutorial/step_10_verifying_cloud_via_tempest.html
[4] http://rally.readthedocs.io/en/latest/tutorial/step_5_task_templates.html
[5] https://github.com/openstack/rally/blob/master/samples/deployments/existing-keystone-v3.json


..
      Licensed under the Apache License, Version 2.0 (the "License"); you may
      not use this file except in compliance with the License. You may obtain
      a copy of the License at

          http://www.apache.org/licenses/LICENSE-2.0

      Unless required by applicable law or agreed to in writing, software
      distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
      WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
      License for the specific language governing permissions and limitations
      under the License.

# TODO(pbourke): fix rst formatting
# TODO(pbourke): move contents of https://etherpad.openstack.org/p/kolla-N-midcycle-osic here
# TODO(pbourke): Reformat headings / sections

==================
OSIC Scale Testing
==================

Overview
========

The OpenStack Innovation Center loaned the Kolla community 131 machines
from August 3rd, 2016 - August 30th, 2016.  This documentation details
our efforts to scale test Kolla and provide real benchmark numbers to assist
Operators in making an operational deployment management (ODM) choice.

Benchmarking Overview
=====================
The first purpose of these benchmarks is to allow the community to compare
their bare-metal servers with the servers used during Kolla scale testing.
The second purpose is to objectively show the performance ofthe servers
under test.

Ultimately the Kolla community recommends evaluating Kolla completely
before making any operational deployment manager (ODM) choice.  That
evaluation may include scale and performance, to determine if Kolla meets the
performance requirements you, the Operator, may have.

There is significant data in this documentation.  The purpose of the data
is to ensure the results are reproducible by others if making an equivalent
comparison.

Overvoew of Servers under Test
==============================
131 identical servers
Model: HP DL380 Gen9
Processor: 2x 12-core Intel E5-2680 v3 @ 2.50GHz
RAM: 256GB (24 of HP brand 2133 MHz Registered ECC Rank 2 16384 MB DIMMS)
Storage: 12x 800GB Intel S3500 SSD in RAID10 or 12x 800GB Intel S3700 SSD in RAID10
NICs: 2x Intel X710 Dual Port 10 GbE

Note: The details of the characterization should go in a separate document
but lets keep it all together for the moment to make collaborating on the review
simpler and split it out before we merge the documentation.

Characteriziations of major subsystems of servers under test
============================================================

CPU Characterization
--------------------
The Kolla Community used the sysbench tool to produce a CPU benchmark.  This
tool works by calculating prime numbers.  In the included execution report,
prime numbers up to 200000 were calculated across 24 cores.

::

    root@729494-comp-s3500-002:~/Linux# sysbench --test=cpu --num-threads=24 --cpu-max-prime=200000 run
    sysbench 0.4.12:  multi-threaded system evaluation benchmark

    Running the test with following options:
    Number of threads: 24

    Doing CPU performance benchmark

    Threads started!
    Done.

    Maximum prime number checked in CPU test: 200000


    Test execution summary:
        total time:                          29.0205s
        total number of events:              10000
        total time taken by event execution: 695.4614
        per-request statistics:
             min:                                 66.33ms
             avg:                                 69.55ms
             max:                                 96.84ms
             approx.  95 percentile:              81.73ms

    Threads fairness:
        events (avg/stddev):           416.6667/0.90
        execution time (avg/stddev):   28.9776/0.02

RAM Characteriziation
---------------------
The Kolla Community used the Intel Memory Latency Checker v3.1a to obtain a
report of the Memory bandwidth and latency.  While this tool is closed-source,
it functions well with Intel Xeon processors and produces a wealth of
information related to the performance of the memory subsystem and chipset.

THe exact output from the tool:

::
    root@729494-comp-s3500-002:~/Linux# ./mlc_avx512
    Intel(R) Memory Latency Checker - v3.1a
    Measuring idle latencies (in ns)...
        Numa node
    Numa node      0       1  
           0    91.4   125.5  
           1   125.3    91.1  

    Measuring Peak Memory Bandwidths for the system
    Bandwidths are in MB/sec (1 MB/sec = 1,000,000 Bytes/sec)
    Using all the threads from each core if Hyper-threading is enabled
    Using traffic with the following read-write ratios
    ALL Reads        :  121964.7  
    3:1 Reads-Writes :  116514.9  
    2:1 Reads-Writes :  115049.8  
    1:1 Reads-Writes :  102771.1  
    Stream-triad like:  109336.4  

    Measuring Memory Bandwidths between nodes within system 
    Bandwidths are in MB/sec (1 MB/sec = 1,000,000 Bytes/sec)
    Using all the threads from each core if Hyper-threading is enabled
    Using Read-only traffic type
        Numa node
    Numa node      0       1  
           0  57845.1 28962.8 
           1  28871.1 57419.3 

    Measuring Loaded Latencies for the system
    Using all the threads from each core if Hyper-threading is enabled
    Using Read-only traffic type
    Inject  Latency Bandwidth
    Delay (ns)  MB/sec
    ==========================
     00000  222.53   121408.3
     00002  222.72   121525.2
     00008  223.32   121663.8
     00015  223.02   121863.0
     00050  220.39   122181.7
     00100  195.38   121052.9
     00200  111.56    79365.2
     00300  103.18    53999.9
     00400   99.62    41155.2
     00500   97.53    33405.6
     00700   96.15    24308.7
     01000   94.80    17340.2
     01300   94.14    13560.3
     01700   93.78    10556.4
     02500   93.47     7411.1
     03500   93.34     5498.2
     05000   93.01     4064.4
     09000   93.00     2562.5
     20000   92.57     1537.5

    Measuring cache-to-cache transfer latency (in ns)...
    Local Socket L2->L2 HIT  latency  33.8
    Local Socket L2->L2 HITM latency  38.1
    Remote Socket LLC->LLC HITM latency (data address homed in writer socket)
          Reader Numa Node
    Writer Numa Node     0       1  
                0      -    81.0  
                1   81.3       -  
    Remote Socket LLC->LLC HITM latency (data address homed in reader socket)
          Reader Numa Node
    Writer Numa Node     0       1  
                0      -    80.1  
                1   81.5       -  

Storage Characterization
------------------------
The Kolla community used the bonnie++ benchmarking tool to characterize the
disk file performance.  We used a filesize of 520GB as bonnie++ operates
correctly only when the file size is double the system RAM.

The exact output from the tool:

::

    root@729494-comp-s3500-002:/openstack# bonnie++ -d /var/lib/nova -s 520G -n 0 -m TEST -f -b -u root
    Using uid:0, gid:0.
    Writing intelligently...done
    Rewriting...done
    Reading intelligently...done
    start 'em...done...done...done...done...done...
    Version  1.97       ------Sequential Output------ --Sequential Input- --Random-
    Concurrency   1     -Per Chr- --Block-- -Rewrite- -Per Chr- --Block-- --Seeks--
    Machine        Size K/sec %CP K/sec %CP K/sec %CP K/sec %CP K/sec %CP  /sec %CP
    TEST           520G           1290982  95 333113  33           537217  30 318.3  98
    Latency                         325ms    4906ms              7290us    2981us

NIC Characterization
--------------------
.. note:: All test results are reported with MTU 1500.

Raw bare metal iperf results for 3 minutes with -t 180 option with MTU 1500:

::
    root@729583-comp-s3700-023:~# iperf -c 172.21.0.66 -t 180
    ------------------------------------------------------------
    Client connecting to 172.21.0.66, TCP port 5001
        TCP window size: 85.0 KByte (default)
    ------------------------------------------------------------
    [  3] local 172.21.0.23 port 34511 connected with 172.21.0.66 port 5001
    [ ID] Interval       Transfer     Bandwidth
    [  3]  0.0-180.0 sec   196 GBytes  9.37 Gbits/sec


System Configuration
====================
Ubuntu 14.04.3 LTS Trustry Tahr
Kernel information: Linux 729494-comp-s3500-002 4.4.0-31-generic #50~14.04.1-Ubuntu SMP Wed Jul 13 01:07:32 UTC 2016 x86_64 x86_64 x86_64 GNU/Linux
Docker version 1.12.0, build 8eab29e
Docker Registry version 2
Docker graph driver: aufs

Docker Information
==================
::

    root@729494-comp-s3500-002:/etc/docker# docker info
    Containers: 1
     Running: 1
     Paused: 0
     Stopped: 0
    Images: 195
    Server Version: 1.12.0
    Storage Driver: aufs
     Root Dir: /var/lib/docker/aufs
     Backing Filesystem: extfs
     Dirs: 141
     Dirperm1 Supported: true
    Logging Driver: json-file
    Cgroup Driver: cgroupfs
    Plugins:
     Volume: local
     Network: null overlay host bridge
    Swarm: inactive
    Runtimes: runc
    Default Runtime: runc
    Security Options: apparmor
    Kernel Version: 4.4.0-31-generic
    Operating System: Ubuntu 14.04.3 LTS
    OSType: linux
    Architecture: x86_64
    CPUs: 48
    Total Memory: 251.8 GiB
    Name: 729494-comp-s3500-002
    ID: RPOX:INEX:FCUQ:A3WQ:BGRG:ULTP:P47P:R3NF:PQEL:JYT3:FDEJ:N3U2
    Docker Root Dir: /var/lib/docker
    Debug Mode (client): false
    Debug Mode (server): false
    Registry: https://index.docker.io/v1/
    WARNING: No swap limit support
    Insecure Registries:
     172.21.0.253:5000
     127.0.0.0/8

Scale Scenario #1
=================
In this scenario the Kolla community tested Kolla with out of the box
defaults.  It was necessary to change a few configuration options related
to making Kolla work in a baic way as described in the quickstart guide.

The inventory file was configured as follows:
3 control nodes
100 compute nodes
0 storage nodes

Deploy Time as mesaured with time: IMPORTANT TODO

The results of this test scenario were that Kolla was able to deploy
OpenStack and the OpenStack deployment was able to create virtual
machines via Nova that had full connectivity to the network.

Scale Scenario #1 worked correctly without any code modification and was
successful.

A summary report of Tempest::

    -------------------------------
     PASS      SKIP          FAIL
     TODO      TODO          TODO
    -------------------------------

A summary report of Rally::


The full results are located in the scale/scenario1/tempest

TODO: We just need to update the values for image, count and concurrency.
The full results are located in scale/scenario1/rally

Potential Bugs Found
--------------------
* Horizon CSS/JS does not appear to be loading

Scale Scenario #2
=================
In this scenario the Kolla community tested Kolla with out of the box
defaults including Ceph as a storage backend to OpenStack services.

The inventory file was configured as follows:
3 control nodes
100 compute nodes
20 storage nodes

The results of this test scenario were that Kolla was able to deploy
OpenStack in 20 minutes (a cut and paste of the time command results
is needed here), and the OpenStack deployment was able to create virtual
machines via Nova that had full connectivity to the network.

Scale Scenario #1 worked correctly without any code modification and was
successful.

A summary report of Tempest::

    -------------------------------
     PASS      SKIP          FAIL
     TODO      TODO          TODO
    -------------------------------

Verification of environment done with rally and tempest.
TODO(coolsvap) convert the json output to rst and add link here

The full results are located in the scale/ubuntu-scenarios/scenario-2

... Follow same style as Scenario #1.

# First we cleaned up the node:

    # time tools/kolla-ansible cleanup -i ~/inventory
    0m51.867s

# Then labeled the disks on the 20 storage nodes:

    # cat ~/label-ceph-disks.yml
    ---
    - hosts: storage

      tasks:
        - shell: "parted {{ item }} -s -- mklabel gpt mkpart KOLLA_CEPH_OSD_BOOTSTRAP 1 -1"
          with_items:
            - /dev/sdb
            - /dev/sdc
            - /dev/sdd
            - /dev/sde
            - /dev/sdf
            - /dev/sdg
            - /dev/sdh
            - /dev/sdi
            - /dev/sdj
            - /dev/sdk

    # time ansible-playbook -i ~/inventory ~/label-ceph-disks.yml
    real    0m3.137e

# Update the inventory to enable Ceph, and redeploy:

    # time tools/kolla-ansible deploy -i ~/inventory

* Ran across issue where DNS is not configured on the nodes, Ceph throws hard to read error:

TASK [ceph : Fetching Ceph keyrings] *******************************************
fatal: [729582-comp-s3700-024.cloud7.osic.rackspace.com]: UNREACHABLE! => {"changed": false, "msg": "Failed to connect to the host via ssh.", "unreachable": true}

Changed inventory to IPs, this should be fixed / improved for Ceph though.
Also we ran across http://docs.openstack.org/developer/kolla/ceph-guide.html#deploy-fails-with-fetching-ceph-keyrings-no-json-object-could-be-decoded -- can't remember why this vol is not being cleaned up by kolla-ansible destroy?

# We forgot we needed build Ceph!

    # time tools/build.py ceph
    0m42.780s

* Monitors were failing to form quorum (read: deploy) with 4 control nodes.
  Bumped to 3 and cleaned / redeployed to proceed. Is this a known ceph thing,
  in which case we document it needs to be an even number, or a kolla bootstrap
  issue?

Verification of environment done with rally and tempest.
TODO(coolsvap) convert the json output to rst and add link here

Potential Bugs Found
--------------------
- Added cirros image is private, need broader visiblity public/protected
- The elasticsearch volume filled /var/lib/docker (which resided on root) 100% ** needs to be
  fixed**

scale Scenario #3
=================
Follow same style s Scenario #2.
