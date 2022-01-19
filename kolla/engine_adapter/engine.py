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

elif conf.engine == "podman":

    import podman

    EngineException = (podman.errors.exceptions.APIError, podman.errors.exceptions.PodmanError)
    
    def EngineClient():
        client = podman.PodmanClient(base_url=conf.podman_base_url) # version='auto' was giving 404 errors, but it's probably even shouldn't be there as it is default
        try:
            client.version()
        except podman.errors.exceptions.APIError as e:
            e.explanation += " Check if podman service is active and address to podman.sock is set correctly through --podman_base_url"
            raise e
        return client
    
else:
    def EngineCLient():
        raise Exception(f"Unsupported engine name given: {conf.engine}")
