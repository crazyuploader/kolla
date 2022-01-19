#!/usr/bin/env python

# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

from distutils.version import StrictVersion

try:
    import docker
except (ImportError, ModuleNotFoundError):
    # Not installed library is covered in build.py
    pass

try:
    import podman
except (ImportError, ModuleNotFoundError):
    pass


def getEngineException(conf):
    if conf.engine == "docker":
        return (docker.errors.DockerException)
    elif conf.engine == "podman":
        return (podman.errors.exceptions.APIError,
                podman.errors.exceptions.PodmanError)
    else:
        raise Exception(f"Unsupported engine name given: {conf.engine}")


def getEngineClient(conf):
    if conf.engine == "docker":
        kwargs_env = docker.utils.kwargs_from_env()
        return docker.DockerClient(version='auto', **kwargs_env)
    elif conf.engine == "podman":
        client = podman.PodmanClient(base_url=conf.podman_base_url)
        try:
            client.version()
        except podman.errors.exceptions.APIError as e:
            e.explanation += " Check if podman service is active and address \
                             to podman.sock is set correctly through \
                             --podman_base_url"
            raise e
        return client
    else:
        raise Exception(f"Unsupported engine name given: {conf.engine}")


def isOldVersion():
    # This function is only for docker
    # Even through requirements demand docker>=3.0.0, kolla-build should be
    # working on lower versions, so this function is kept.
    dc_running_ver = StrictVersion(docker.version)
    return dc_running_ver < StrictVersion('3.0.0')
