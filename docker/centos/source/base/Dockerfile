FROM %%KOLLA_NAMESPACE%%/centos-binary-base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Additional dependencies on top of the binary base that are required for
# building/installing source components
RUN yum install -y \
    MySQL-python \
    git \
    python-pip \
    gcc \
    tar \
    openssl-devel \
    libffi-devel \
  && yum clean all

RUN pip install --upgrade pip
