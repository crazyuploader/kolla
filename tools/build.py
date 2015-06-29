#!/usr/bin/env python

#TODO: Allow image pushing
#TODO: Single image building w/ optional partent building
#TODO: Build only missing images
#TODO: Execute the source install script that will pull down and create tarball

import argparse
import datetime
import os
import Queue
import shutil
import subprocess
import sys
import tempfile
from threading import Thread
import time
import traceback

class Object(object):
    pass

class WorkerThread(Thread):
    def __init__(self, queue):
        self.queue = queue
        Thread.__init__(self)

    def run(self):
        """ Executes tasks until the queue is empty """
        while True:
            try:
                data = self.queue.get(block=False)
                builder(data)
                self.queue.task_done()
            except Queue.Empty:
                break
            except:
                traceback.print_exc()
                self.queue.task_done()

def builder(image):
    #TODO(SamYaple): Pipe logs to individual log out which can be tail'd
    #subprocess.call(['docker', 'build', '--rm', '-t', image['fullname'], image['path']], stdout=subprocess.PIPE)
    subprocess.call(['docker', 'build', '--rm', '-t', image['fullname'], image['path']])

def argParser():
    #TODO(SamYaple): Flag parity with existing bash script
    parser = argparse.ArgumentParser(description='Kolla build script')
    parser.add_argument('-n','--namespace',
                        help='Set the Docker namespace name',
                        type=str,
                        default='kollaglue'
                        )
    parser.add_argument('--tag',
                        help='Set the Docker tag',
                        type=str,
                        default='latest'
                        )
    parser.add_argument('-b','--base',
                        help='The base distro to use when building',
                        type=str,
                        default='centos'
                        )
    parser.add_argument('-t','--type',
                        help='The method of the Openstack install',
                        type=str,
                        default='binary'
                        )
    parser.add_argument('-T','--threads',
                        help='The number of threads to use while building',
                        type=int,
                        default=8
                        )
    return vars(parser.parse_args())

class KollaWorker():
    def __init__(self, base, type_):
        self.kolla_dir = os.path.join(sys.path[0], '..')
        self.images_dir = os.path.join(self.kolla_dir, 'docker')
        self.base = base
        self.type_ = type_

    def setupWorkingDir(self):
        """ Creates a working directory for use while building """
        ts = time.time()
        ts = datetime.datetime.fromtimestamp(ts).strftime('%Y-%m-%d_%H-%M-%S_')
        self.temp_dir = tempfile.mkdtemp(prefix='kolla-' + ts)
        self.working_dir = os.path.join(self.temp_dir, 'docker')
        shutil.copytree(self.images_dir, self.working_dir)

    def findDockerfiles(self):
        """ Recursive search for Dockerfiles in the working directory """
        self.docker_build_paths = list()
        path = os.path.join(self.working_dir, self.base, self.type_)

        for root, dirs, names in os.walk(path):
            if 'Dockerfile' in names:
                self.docker_build_paths.append(root)

    def cleanup(self):
        """ Remove temp files """
        shutil.rmtree(self.temp_dir)

    def sortImages(self):
        """ Build images dependency tiers """
        images_to_process = self.images

        self.tiers = list()
        while images_to_process:
            self.tiers.append(list())
            processed_images = list()

            for image in images_to_process:
                if image['parent'] == None:
                    self.tiers[-1].append(image)
                    processed_images.append(image)
                if len(self.tiers) > 1:
                    for parent in self.tiers[-2]:
                        if image['parent'] == parent['fullname']:
                            self.tiers[-1].append(image)
                            processed_images.append(image)

            #TODO(SamYaple): Improve error handling in this section
            if not processed_images:
                print('Could not find parent image from some images. Aborting')
                for image in images_to_process:
                    print(image['name'], image['parent'])
                sys.exit()

            # You cannot modify a list while using the list in a for loop as it
            # will produce unexpected results by messing up the index so we
            # build a seperate list and remove them here instead
            for image in processed_images:
                images_to_process.remove(image)


    def buildQueues(self, namespace, prefix, tag):
        """
           Return a list of Queues that have been organized into a hierarchy
           based on dependencies
        """
        self.images = list()

        # Walk all of the Dockerfiles and replace the %%KOLLA%% variables
        for path in self.docker_build_paths:
            with open(os.path.join(path, 'Dockerfile')) as f:
                content = f.read().replace('%%KOLLA_NAMESPACE%%', namespace)
                content = content.replace('%%KOLLA_PREFIX%%', prefix)
                content = content.replace('%%KOLLA_TAG%%', tag)
            with open(os.path.join(path, 'Dockerfile'), 'w') as f:
                f.write(content)

            image = dict()
            image['name'] = os.path.basename(path)
            image['fullname'] = os.path.join(namespace, prefix, \
                                             image['name'], tag)
            image['path'] = path
            image['parent'] = content.split(' ')[1].split('\n')[0]
            if not namespace in image['parent']:
                image['parent'] = None

            self.images.append(image)

        self.sortImages()

        pools = list()
        for tier in self.tiers:
            pool = Queue.Queue()
            for image in tier:
                pool.put(image)

            pools.append(pool)

        return pools

def main():
    args = argParser()

    # Returns a list of Queues for us to loop through
    kolla = KollaWorker(args['base'], args['type'])
    kolla.setupWorkingDir()
    kolla.findDockerfiles()
    image_pools = kolla.buildQueues(args['namespace'],
                                    args['base'] + '-' + args['type'] + '-',
                                    args['tag']
                                    )

    for pool in image_pools:
        for x in xrange(args['threads']):
            WorkerThread(pool).start()
        # block until queue is empty
        pool.join()
        print('============')

    kolla.cleanup()

if __name__ == '__main__':
    main()
