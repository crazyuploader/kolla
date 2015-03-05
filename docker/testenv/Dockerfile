FROM kollaglue/fedora-rdo-base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Install required packages
RUN yum -y install jq && yum clean all

# Copy start-up script
ADD start.sh /start.sh

# Start test runner
CMD ["/start.sh"]
