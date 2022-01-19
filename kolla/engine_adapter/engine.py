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
        return docker.DockerClient(version='auto' ,**kwargs_env)
    
    def IsOldVersion():
        dc_running_ver = StrictVersion(docker.version)
        return dc_running_ver < StrictVersion('3.0.0')

else:
    def EngineCLient():
        raise Exception(f"Unsupported engine name given: {conf.engine}")
