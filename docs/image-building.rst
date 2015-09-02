Image building
==============

The ``tools/build.py`` script in this repository is
responsible for building docker images. 

Guide
-----

In general, you will build images like this:

::

    $ tools/build.py

By default, the above command would build all images based on centos image.

If you want to change the base distro image, add ``-b``:

::

    $ tools/build.py -b ubuntu

There are some available base distro image:

- fedora
- centos
- oraclelinux
- ubuntu
- debian

To push the image after building, add ``--push``:

::

    $ tools/build.py --push


If you want to build keystone image only, just use the command like:

::

    $ tools/build.py keystone


If you want to build both keystone and nova, just use the command like:

::

    $ tools/build.py keystone nova


``tools/build.py`` use ``kollaglue`` as default namespace. If you
want to push images to your dockerhub, change the namespace like:

::

   $ tools/build.py -n yourusername --push
