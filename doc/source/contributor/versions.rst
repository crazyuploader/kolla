===========================
Versions of used components
===========================

Kolla project images cover several distributions on multiple architectures. Not
all packages come from distribution repositories. Table below tries to provide
information about those which come from 3rdparty sources.

.. note::
    When table mentions 'CentOS' it means both CentOS Stream 9 and Rocky Linux 9.
    
==============  ================  =============================================
 Name           Minimal Version    Package source information
==============  ================  =============================================
 Elasticsearch  7.10               `Elasticsearch install guide`_
 Logstash       7.17               `Logstash install guide`_
 Kibana         7.10               `Kibana install guide`_
 InfluxDB       1.8.10             `InfluxDB upstream repo`_
 Telegraf       1.24.2             `InfluxDB upstream repo`_
 TD Agent       4.4.1              `TreasureData install guide`_
 ProxySQL       2.4.4              `ProxySQL repository`_
 HAProxy        2.4.17             - CentOS: distro repository
                                   - Debian: distro repository
                                   - Ubuntu: distro repository
 Erlang         25.1.1             - CentOS aarch64:
                                     `Hrw's COPR`_
                                   - CentOS x86-64:
                                     `Team RabbitMQ 'PackageCloud' repository`_
                                   - Debian/Ubuntu:
                                     `Team RabbitMQ 'Modern Erlang' PPA`_
 Rabbitmq       3.10.10            - CentOS:
                                     `Team RabbitMQ 'PackageCloud' repository`_
                                   - Debian/Ubuntu:
                                     `Team RabbitMQ 'Cloudsmith' repository`_
 Grafana        9.2                `Grafana install guide`_
 OpenVSwitch    2.15/2.17          - CentOS: RDO repository
                                   - Debian: 2.15 in "backports" distro
                                     repository
                                   - Ubuntu: Ubuntu Cloud Archive repository
 QEMU           6.2/7.1            - CentOS: distro repository
                                   - Debian: 'backports' distro repository
                                   - Ubuntu: 6.2 in distro repository
 libvirt        8.0                - CentOS: distro repository
                                   - Debian: 'backports' distro repository
                                   - Ubuntu: distro repository
 MariaDB        10.6.10 (LTS)      `MariaDB Community downloads`_
 Galera         26.4.12 (LTS)      `MariaDB Community downloads`_
==============  ================  =============================================

.. _`InfluxDB upstream repo`: https://repos.influxdata.com/
.. _`Elasticsearch install guide`: https://www.elastic.co/guide/en/elasticsearch/reference/7.10/install-elasticsearch.html
.. _`Kibana install guide`: https://www.elastic.co/guide/en/kibana/7.10/install.html
.. _`Logstash install guide`: https://www.elastic.co/guide/en/logstash/7.9/installing-logstash.html
.. _`TreasureData install guide`: https://www.fluentd.org/download
.. _`ProxySQL repository`: https://repo.proxysql.com/ProxySQL/proxysql-2.4.x/

.. _`Team RabbitMQ 'Cloudsmith' repository`: https://www.rabbitmq.com/install-debian.html#apt-cloudsmith
.. _`Team RabbitMQ 'Modern Erlang' PPA`: https://launchpad.net/~rabbitmq/+archive/ubuntu/rabbitmq-erlang
.. _`Team RabbitMQ 'PackageCloud' repository`: https://www.rabbitmq.com/install-rpm.html#package-cloud
.. _`Hrw's COPR`: https://copr.fedorainfracloud.org/coprs/hrw/erlang-for-rabbitmq/

.. _`Grafana install guide`: https://grafana.com/grafana/download?platform=linux&edition=oss
.. _`MariaDB Community downloads`: https://mariadb.com/downloads/community/
