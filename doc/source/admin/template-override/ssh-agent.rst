=============================================================
Building images with SSH agent forwaring and without BuildKit
=============================================================

Sometimes it may be required to install in the containers
additional packages that are stored in non-public repositories
with restricted access. In such case, utilizing a SSH agent
is a reliable option for accessing the protected repository
without revealing passwords/secrets.

Recently an useful feature for achieving SSH agent forwarding
in the Docker build procedure was introduced into Docker engine
as an enhancement [1][2]. However, currently the `docker-py`
library, used by Kolla, does not support the Docker BuildKit
toolkit [3], which is crucial for this process. Therefore,
currently there is no easy way to utilize agent forwarding
during Docker images building.

Until a necessary fix will be introduced in `docker-py`,
a proposed approach is to expose Unix file socket used by
SSH agent and forward communication there via TCP connection [4].


Run ssh-agent and add key
-------------------------

Spawn ssh-agent process and add there your SSH key as usual:

.. code-block:: console

    eval $(ssh-agent)
    ssh-add ~/.ssh/your-ssh-key


Spawn socat
-----------

Spawn forwarder, that will expose Unix file socket on a given TCP port:

.. code-block:: console

    socat TCP-LISTEN:56789,reuseaddr,fork UNIX-CLIENT:${SSH_AUTH_SOCK} &

Note it may be good to add `range=127.0.0.1/32` as an option to the first
command line argument, so the exposure will be limited to certain host
or network range.


Override Kolla template
-----------------------

Now all one needs to do is to prefix `git clone` operation with additional
shell call that will redirect connections from local SSH agent socket
to the real, exposed one.

If the project you want to install is a dependency for some other with
already existing template, you can utilize the templates override mechanism.
For example like this:

.. code-block::

    {% extends parent_template %}

    {% block glance_base_header %}
    RUN apt update; apt install --assume-yes socat openssh-client
    ENV SSH_AUTH_SOCK /tmp/ssh_auth_sock
    RUN /bin/sh -c "socat -v UNIX-LISTEN:${SSH_AUTH_SOCK},unlink-early,mode=777,fork TCP:127.0.0.1:56789 &> /dev/null &" \
        && git clone ssh://github.com/my-account/my-project -b master /tmp/my_project
    {% endblock %}

    {% block glance_base_footer %}
    RUN pip install --no-deps --ignore-installed /tmp/my_project
    {% endblock %}


Note that in order to make it work, an argument `--net=host` to `kolla-build`
command may be necessary (depending on where your ssh-agent is started).


Example kolla-build command for the override as given above

.. code-block::

    kolla-build my-project --config-file kolla-build.conf --template-override my-project-override.j2 --net=host


References
----------

[1]: https://medium.com/@tonistiigi/build-secrets-and-ssh-forwarding-in-docker-18-09-ae8161d066
[2]: https://docs.docker.com/develop/develop-images/build_enhancements/#using-ssh-to-access-private-data-in-builds
[3]: https://github.com/docker/docker-py/issues/2230
[4]: https://stackoverflow.com/questions/43418188/ssh-agent-forwarding-during-docker-build
