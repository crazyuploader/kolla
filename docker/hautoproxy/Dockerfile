FROM fedora:20
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install haproxy python-jinja2 && yum clean all

COPY ./haproxy.cfg.tmpl /etc/haproxy/templates/

COPY ./start.py /

CMD ["/start.py"]
