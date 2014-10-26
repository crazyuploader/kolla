FROM kollaglue/fedora-rdo-base
MAINTAINER Venkat Sundaram <tsv@hp.com>

ADD ./start.sh /start.sh

# Install required packages
RUN yum install -y gcc Cython sqlite-devel mysql-devel

# Get and extract the Barbican Icehouse tar
RUN curl -o /barbican-2014.1.tar.gz https://launchpad.net/barbican/icehouse/icehouse/+download/barbican-2014.1.tar.gz -L
RUN tar -xzf barbican-2014.1.tar.gz

# Install Barbican requirements
RUN pip install -r barbican-2014.1/requirements.txt
RUN pip install MySQL-python

# Install Barbican
RUN cd /barbican-2014.1 ; python setup.py install

# Configure Barbican
RUN mkdir -p /etc/barbican
RUN mkdir -p /var/log/barbican
RUN cp -r /barbican-2014.1/etc/barbican/* /etc/barbican 

# Instal uwsgi as that is what we will use to run Barbican
RUN pip install uwsgi

# Cleanup files not required anymore
RUN rm -rf /barbican-2014.1
RUN rm -rf /barbican-2014.1.tar.gz

# Expose the dev and admin ports
EXPOSE 9311 9312

CMD ["/start.sh"]
