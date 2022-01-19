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
import sys

from oslo_config import cfg

import kolla.common.config as common_config

conf = cfg.ConfigOpts()
common_config.parse(conf, sys.argv[1:], prog='kolla-build')

EngineException = ()


if conf.engine == "docker":

    import docker

    EngineException = (docker.errors.DockerException)

    def EngineClient():
        kwargs_env = docker.utils.kwargs_from_env()
        return docker.DockerClient(version='auto', **kwargs_env)

    def IsOldVersion():
        dc_running_ver = StrictVersion(docker.version)
        return dc_running_ver < StrictVersion('3.0.0')

else:
    def EngineCLient():
        raise Exception(f"Unsupported engine name given: {conf.engine}")
