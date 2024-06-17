.. _running-in-development:

==================================
Running Kolla Build in development
==================================

The recommended way to run in development
-----------------------------------------

Remember to install in editable mode (``-e``). Run the following from
inside the repository:

.. code-block:: console

    python3 -m venv ~/path/to/venv
    source ~/path/to/venv/bin/activate
    python3 -m pip install -e .
    kolla-build ...
