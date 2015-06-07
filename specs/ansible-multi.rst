..
   This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode

==================
Multi-node Ansible
==================

This blueprint specifies an approach to automate the deployment of OpenStack
using Ansible and Docker best practices.  The overriding principles used in
this specification are simplicity, optimizing deployment time, and flexibility.

Problem description
===================

Kolla can be deployed multi-node currently.  To do so, the environment
variables must be hand edited to define the hosts to connect to for various
services.  This is clearly suboptimal.

To implement HA in our containers, we need multi-node deployment operational
so we can validate the high availability implementation.

To solve this problem this blueprint chooses Ansible as a deployment tool and
recommends specific approaches to direct the implementation.

Use cases
---------

1. Deploy Kolla's Docker containers mutli-node and generate a one-hundred node
   working OpenStack deployment out of the box with minimal Operator
   configuration.
2. Offer a fully customizable configuration enabling an unopinionated
   deployment of OpenStack.
2. Upgrade an OpenStack deployment by Operator command.

Proposed change
===============

There are two major dependency changes required to implement this
specification.

First, docker-compose keeps changing external python interfaces, making
docker-compose unsuitable for use with Ansible.  In addition docker-compose
does nearly the same job as Ansible, but only single-node.  To keep with
Ansible best practices, we can not use pure key-value pairs for custom
parameters.  As a result of these problems, this specification recommends
two workflows.

Developer Workflow is the existing workflow we all know and love.  This is the
developer workflow which keeps docker-compose as a dependency.  Normal
development workflow for developing new container content will only change
by renaming the kolla script kolla-compose.  There are no other changes to the
developer workflow with this specification.  The renamed kolla-compose shell
script will be retained and used for AIO development of container content.

Deployment Workflow is a new workflow which uses only the docker Ansible
module as a dependency.  Since this is a new design model, there will be
some impact to the existing developer experience with Kolla.  Kolla
developers should help create the Ansible defaults file (to be explained
later) based upon the crudini defaults where the developers are experts.  An
additional kolla shell script will be created to simplify the user experience
so users don't have to interact directly with Ansible called kolla-ansible.

Second, to support our downstreams (specifically TripleO) we absolutely must
retain existing support for our opinioinated key/value architectural model.
This model does not mesh well with the best practices of Ansible that enable
Operators to fully customize their deployment.

To facilitate the adoption of Kolla container content outside of the Kolla
implementation, we will introduce a variable "USE_CRUDINI".  This permits both
our development workflow and downstream adoption to proceed without impacting
the integration approaches approaches used to develop or adopt container technology.
The key rationale is Kolla containers will become more usable to a wider variety
of audiences, and improve the overall implemntation.

If this CRUDINI variable is set to "TRUE" then the original crudini
methodology will be used to configure containers.  If this variable is set to
FALSE, an environment to file mapping python tool will be executed.
An example implementation of each container:

    if [[ $USE_CRUDINI -eq "TRUE" ]]; then
        run_crudini
    elif:
        python /opt/kolla/parse_env_files.py
    fi

The true implication of this change is that we must now maintain two sets of
container configuration.  One method using crudini and one using Ansible.  The
Project Technical Lead has recruited a team of five individuals from the
Kolla community to maintain the Ansible implementations so this will not
introduce extra work for the existing container content development effort.
This experienced Ansible team will execute the job of maintaining the Ansible
deployment methodology along with other interested parties from the community.

Finally we will implement a complete Anisble deployment system.  The details
of the implementation are covered in a later section in this specification.
We estimate this will be approximately ~1000 LOC defining ~100 Ansible tasks.
We further estimate the total code base when complete will be under 6 KLOC.

This new model of configuration maintains the immutable, declartive, and
idemptoent nature of the Kolla containers, as defined by our current Kolla
best practices while introducing completely customizable configuration.

Security impact
---------------

None.

Performance Impact
------------------

Multi-node deployment speed will be rapidly improved.

Implementation
==============

On container start, an Ansible module called files_to_dict.py will combine
a default configuration file and an operator augmentation file if one is
available into a JSON ecoded dictionary on the target host for the container.

The JSON encoded dictionary will be decoded inside the container using a
python tool called parse_env_files.py.  This dictionary will be passed
into the container via the Docker environment.  The environemnt per variable
for Docker is 4MB.  We are highly unlikely to run into system implementation
limits with this approach.  The parse_env_files.py tool will convert the JSON
encoded dictionary into the configuration files in the target container for
the microservices.

How this is done is an implementation detail but a review is underway to
implement this technology

    https://review.openstack.org/#/c/182168/

An ansible role represents a service in OpenStack.  The Ansible role contains
3 major sections.  This same pattern will be used for all supported
OpenStack containers.

Each ansible role has a set of default K/V pairs.  An example K/V file for
Keystone is:

    ---
    container: "keystone"
    database_password: "{{ database_keystone_password }}"


The second major section of a Ansible role are the role tasks.  The seven
tasks we will implement per role (i.e. OpenStack Service):

 * bootstrap - database initialization and add roles to keystone
 * pull - pulls the latest container from the registry
 * main - Does the main job of orchestrating the container
 * config - Joins the default configuration and the user augmented
   configuration converting it into a JSON encoded dictionary passed to the
   container
 * start - Similar in nature to a docker compose YAML file - defines the
   defaults for the container start operation.
 * stop - Stops the container
 * upgrade - Upgrades to the latest container content

The details of how these role tasks operate is an implementation detail.

Finally each ansible role has a default template.  An example of a default
template for Keystone is:

    [DEFAULT]
    verbose = {{ keystone_verbose }}
    debug = {{ keystone_debug }}

    bind_host = {{ ansible_br_mgmt['ipv4']['address'] }}

    admin_token = {{ keystone_admin_token }}

    public_endpoint = http://{{ keystone_service_ip }}:{{ keystone_service_public_port }}
    admin_endpoint = http://{{ keystone_service_ip }}:{{ keystone_service_admin_port }}

    log_file = {{ keystone_log_file }}
    log_dir = {{ keystone_log_dir }}

    [database]
    connection = mysql://{{ keystone_db_user }}:{{ database_keystone_password }}@{{ keystone_service_ip }}/keystone

    [revoke]
    driver = keystone.contrib.revoke.backends.sql.Revoke

This role default will contain sufficient mandatory configuration options to
create a working deployment.  If the Operator wishes to augment the keystone
configuration, an augmentation file can be added to the deployment.  An example
augmentation file in /etc/kolla/keystone.aug is:

    [DEFAULT]
    public_endpoint = https://{{ keystone_service_ip }}:{{ keystone_service_public_port }}

    [ipman]
    life = "Two Words. Horizontal. Vertical. Make a mistake - Horizontal.  Stay standing and you win."

This augmentation file will keep the original default configurations but
replace public_endpoint with an https endpoint instead of an http endpoint.
Further the [ipman] section will be added to the JSON encoded dictionary along
with his quote.

The result of this Ansible best practice is that additional configuration may
be added to the augmentation file created by files_to_dict and correctly
merged in the JSON encoded dictionary passed to the container and parsed
by parse_env_files.py.

The final implication of these Ansible best practices is that an Operator can
deploy in 1 hour or less a one-hundred node OpenStack deployment out of the
box using Kolla containers with Ansible deployment tooling with minimal
configuration.  If additional customization is required for the Operator's
environment, this can be achieved via augmentation files developed by the
Operator.

NB: to override any default K/V pair (the key is located in {{ }} above and
replaced by the value by Ansible), there is one global override file to
configure the deployment called /etc/kolla/globals.conf.

We will implement a simple shell script called kolla-ansible which wraps
ansible-playbook.  It will implement four commands which operate on the
OpenStack deployment globally.  It will automatically load the globals.conf
overrides and execute the appropriate roles for all of the deployed containers.
The initial supported commands are:

1. kolla-ansible deploy
2. kolla-ansible start
3. kolla-ansible stop
4. kolla-ansible upgrade

Ansible supports a model of deployment using an inventory file.  The inventory
file specifies which nodes get assigned which roles.  For an example of an
inventory file, see:

    https://github.com/SamYaple/yaodu/blob/master/ansible/inventories/production

To the untrained eye, this looks like a bunch of heavy wizardy.  I personally
believe we will in some way merge our globals.conf and the inventory file into
one master configuration file and generate the globals.conf and Ansible-specific
inventory file on each kolla-ansible operation.  The long term goal is to get
to one configuration file with "all the things" needed to deploy OpenStack.
This would permit a GUI to simply configure the deployment.

How this is done or if it is done remains an implementation detail which may
warrant expanding this specification or a completely new specification in the
future.  As we obtain more experience with what we are developing, we will
have a more complete picture of what this master configuration file format will be.

The implementation described in this section is just a sample of the
implementation details required.  We intend to refactor Sam Yaple's fantastic
vision with yaodu (https://github.com/SamYaple/yaodu/) into Kolla to
implement Ansible deployment of OpenStack while retaining Kolla, Docker, and
Ansible best practices and conventions.

Assignee(s)
-----------

Primary assignees:

diga
fangfenghua
harmw
samyaple
sdake

The kolla core team will support and execute this specification through normal
workflow operations.

Work Items
----------

1. Conditionalize containers with USE_CRUDINI environment variable
2. Finish the job on https://review.openstack.org/#/c/182168/
3. Rename kolla kolla-compose and create a new kolla-ansible script to manage
   playbook operation.
4. Refactor the remaining portions of yaodu that are compatible with Kolla into
   the Kolla code base.
5. Implement our existing crudini defaults in Ansible.

Testing
=======

Functional tests will be implemented in the OpenStack check/gating system to
automatically check that the Ansible deployment works for an AIO environment.

Documentation Impact
====================

The develoepr quickstart must be augmented with instructions to use the new
Ansible deployment methodology.
