FROM {{ namespace }}/{{ image_prefix}}openstack-base:{{ tag }}
MAINTAINER {{ maintainer }}

{% block panko_base_header %}{% endblock %}

{% import "macros.j2" as macros with context %}

{% if install_type == 'binary' %}
    {% if base_distro in ['ubuntu'] %}
        {% set panko_base_packages = [
            'panko-common']
         %}

    {% elif base_distro in ['centos', 'fedora', 'oraclelinux', 'rhel'] %}
        {% set panko_base_packages = [
            'openstack-panko-common']
         %}

    {% endif %}

{{ macros.install_packages(panko_base_packages | customizable("packages")) }}

{% elif install_type == 'source' %}

ADD panko-base-archive /panko-base-source
RUN ln -s panko-base-source/* panko \
    && useradd --user-group panko \
    && /var/lib/kolla/venv/bin/pip --no-cache-dir install --upgrade -c requirements/upper-constraints.txt /panko \
    && mkdir -p /etc/panko /home/panko \
    && cp -r /panko/etc/* /etc/panko/ \
    && chown -R panko: /etc/panko /home/panko

{% endif %}

COPY extend_start.sh /usr/local/bin/kolla_extend_start

RUN usermod -a -G kolla panko \
    && touch /usr/local/bin/kolla_panko_extend_start \
    && chmod 755 /usr/local/bin/kolla_extend_start /usr/local/bin/kolla_panko_extend_start

{% block panko_base_footer %}{% endblock %}
{% block footer %}{% endblock %}
{{ include_footer }
