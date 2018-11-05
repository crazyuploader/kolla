FROM {{ namespace }}/{{ image_prefix }}openstack-base:{{ tag }}
LABEL maintainer="{{ maintainer }}" name="{{ image_name }}" build-date="{{ build_date }}"

{% block masakari_monitors_header %}{% endblock %}

{% import "macros.j2" as macros with context %}

{{ macros.configure_user(name='masakari') }}

{% if install_type == 'binary' %}

RUN echo '{{ install_type }} not yet available for {{ base_distro }}' \
    && /bin/false

{% elif install_type == 'source' %}

ADD masakari-monitors-archive /masakari-monitors-source

{% set masakari_monitors_pip_packages = [
    '/masakari-monitors'
] %}

RUN ln -s masakari-monitors-source/* masakari-monitors \
    && {{ macros.install_pip(masakari_monitors_pip_packages | customizable("pip_packages")) }} \
    && mkdir -p /etc/masakarimonitors \
    && chown -R masakari: /etc/masakarimonitors

{% endif %}

{% block masakari_monitors_footer %}{% endblock %}
