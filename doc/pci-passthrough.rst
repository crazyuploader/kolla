PCI Passthrough
===============

PCI Passthrough refers to a mechanism by which a VM can be given some level of
control over a hardware PCI device on the hypervisor host. There are a few
technologies that allow this to occur at the hardware level and each hypervisor
implements them slightly differently. For the purposes of this documentation,
we'll cover how Nova manages passthrough with KVM.

.. WARNING::
  At the moment, Kolla cannot perform SR-IOV passthrough, at least for physical
  functions (PF) (I have not tested virtual functions). The nova-libvirt
  container requires access to ``/dev/vfio/*`` in order to manage the
  pass-through. There is a pending `bug report`_ in Launchpad to address this.

.. _bug report: https://bugs.launchpad.net/kolla/+bug/1585777


Background on PCI Passthrough
-----------------------------

There are 3 distinct types of PCI passthrough in the KVM hypervisor:

- Legacy KVM PCI Passthrough
- SR-IOV Virtual Functions (VF)
- SR-IOV Physical Functions (PF)

Legacy KVM Passthrough
~~~~~~~~~~~~~~~~~~~~~~

Legacy KVM passthrough has been around for a long time, but presents problems
for things like UEFI Secure Boot. The problem is that the address space to
control the hardware given to the VM is afforded minimal enforcement. This means
that there are no guarantees that the VM cannot manipulate the host operating
system or potentially other VMs via `hardware manipulation`_.

.. _hardware manipulation: http://theinvisiblethings.blogspot.com/2010/04/remotely-attacking-network-cards-or-why.html

This mode does not appear to be supported in Nova anymore (confirmation needed).

SR-IOV Virtual Functions
~~~~~~~~~~~~~~~~~~~~~~~~

Single-Root Input/Output Virtualization (SR-IOV) is a specification for PCI
Express resource isolation originally intended for network function
virtualization (NFV). NFV allows multiple VMs to share dedicated access to a
network interface. Usually, this is implemented via VLAN segmentation by
creating Virtual Functions (VF).

Network cards that support virtual functions allow specification of how many
through the driver in the host operating system. Some cards can allow up to 128
VFs. As of Linux Kernel 3.8.x and above, this number can be changed via the /sys
filesystem interface to the driver. Prior to that, it must be determined at the
time the driver is loaded. Neutron has the ability to map VFs to a given VLAN
and physical network. The VF is mapped to a Neutron port and then provided to
the VM.

A key feature of SR-IOV, is that separation is enforced in the hardware
implementation of Access Control Services (ACS). This function ensures that
VF's cannot interact with each other without going through the root PCIe switch.
This is important to ensure policies enforced by UEFI Secure Boot and Trusted
eXecution Technology (TXT) can properly isolate VM resources from corrupting
each other or even the host.

For more in-depth reading on SR-IOV, see the Intel `SR-IOV Primer`.

.. _SR-IOV Primer: http://www.intel.com/content/www/us/en/pci-express/pci-sig-sr-iov-primer-sr-iov-technology-paper.html

SR-IOV Physical Functions
~~~~~~~~~~~~~~~~~~~~~~~~~

While SR-IOV was originally created for virtual functions and shared access to
network interface hardware, the same technology can also be used to provide
physical functions (PF) to virtual machines. This functionally works much like
the legacy PCI passthrough, except the additional protections provided by SR-IOV
are also in place to ensure VMs cannot manipulate memory locations that are not
isolated to them. In contrast to VF's, when a PF is used, the entire card
becomes dedicated to the virtual machine and cannot be shared. In fact, not even
the host operating system will see it appear on the PCIe bus anymore.

SR-IOV PF's are particularly useful for virtualization of network infrastructure
where the VM may need an 802.1Q trunk or virtualization of network security
infrastructure that require dedicated hardware for promiscuous mode access to
the network card.

Most recently, SR-IOV has been applied to GPUs as well, allowing for
high-performance 3D graphics rendering in virtual machines.

How to Implement in Nova (Mitaka)
----------------------------------

1. Enable VT-d and SR-IOV in UEFI
2. Enable SR-IOV in the kernel
3. Identify hardware
4. Configure Nova
5. Configure Neutron (optional: needed for VF support)
6. Configure the flavor

Enable VT-d and SR-IOV in UEFI
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
This varies from system to system. See your system manual on how to enable this.

Enable SR-IOV in Linux Kernel
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

As of RedHat 7.1 (and derivatives), SR-IOV is disabled by default. In order to
activate it, you need to provide an argument to the IOMMU driver as a boot time
parameter. For Intel processors on CentOS, perform the following and reboot.

::
  grubby --args="intel_iommu=on" --update-kernel=ALL

Verify that IOMMU is enabled by running ``dmesg | grep -e IOMMU``. Specifically
you are looking for the following:

::
  [    0.000000] Intel-IOMMU: enabled

Identify hardware
~~~~~~~~~~~~~~~~~

Identify the specific hardware you wish to enable for SR-IOV passthrough. Run
``lspci -nn`` to list all PCIe devices on the host. If you have multiple devices
that use the same chipset (for instance multiple Intel 82599ES cards), but do
not wish to pass all of them through to VMs, note the device addresses.

Example output.
::
  03:00.0 Ethernet controller [0200]: Intel Corporation 82599ES 10-Gigabit SFI/SFP+ Network Connection [8086:10fb] (rev 01)
  03:00.1 Ethernet controller [0200]: Intel Corporation 82599ES 10-Gigabit SFI/SFP+ Network Connection [8086:10fb] (rev 01)
  07:00.0 Ethernet controller [0200]: Intel Corporation 82599ES 10-Gigabit SFI/SFP+ Network Connection [8086:10fb] (rev 01)
  07:00.1 Ethernet controller [0200]: Intel Corporation 82599ES 10-Gigabit SFI/SFP+ Network Connection [8086:10fb] (rev 01)
  41:00.0 Ethernet controller [0200]: Intel Corporation Ethernet Controller 10-Gigabit X540-AT2 [8086:1528] (rev 01)
  41:00.1 Ethernet controller [0200]: Intel Corporation Ethernet Controller 10-Gigabit X540-AT2 [8086:1528] (rev 01)

The leftmost number is the device address (i.e. ``03:00.0``). The hexadecimal
numbers to the right are the vendor id and product id, which we will need next.

.. TIP::
  If you are unsure which PCIe device is mapped to a given interface, the
  ``ethtool`` utility can reveal this for you. In this example, ``ens3f0`` is
  located at the PCIe address ``07:00.0`` above.
  ::
    ethtool -i ens3f0 | grep ^bus-info
    bus-info: 0000:07:00.0

Configure Nova
~~~~~~~~~~~~~~

Three Nova services must be configured to support SR-IOV: nova-compute,
nova-scheduler, nova-api. In Kolla, we can do much of this in a single
configuration file, however.

On the deployment host, modify ``/etc/kolla/config/nova.conf`` to include
the following (modified for your needs):

::
  [DEFAULT]
  # Configuration for nova-compute
  pci_passthrough_whitelist = [{"vendor_id": "8086", "product_id": "10fb"}]

  # Configureation for nova-api
  pci_alias = {"name": "capture_nic", "vendor_id": "8086", "product_id": "10fb", "device_type": "type-PF"}

  # Configuration for nova-scheduler
  scheduler_available_filters=nova.scheduler.filters.all_filters
  scheduler_default_filters=RetryFilter,AvailabilityZoneFilter,RamFilter,ComputeFilter,ComputeCapabilitiesFilter,ImagePropertiesFilter,CoreFilter,PciPassthroughFilter

The ``vendor_id`` and ``product_id`` are taken directly from the ``lspci``
output. The ``pci_passthrough_whitelist`` tells nova-compute which devices to
add to the PCI devices that it reports to the database. If you want to limit
which devices are selected by nova-compute, you can also specify an address. You
can also add additional devices in the list.

::
  pci_passthrough_whitelist = [{"vendor_id": "8086", "product_id": "10fb", "address": "07:00.*"},
                               {"vendor_id": "8086", "product_id": "1528", "address": "41:00.01"}]

.. NOTE::
  If you are specifying bus address information and not all of your servers are
  exactly the same, or you only wish to target hardware on specific servers,
  you should put the pci_passthrough_whitelist portion of the configuration in
  ``/etc/kolla/config/nova/{{ inventory_hostname }}/nova.conf``. This will
  isolate the configuration to only that host.

The ``pci_alias`` directive is used to translate metadata associated with a
flavor to a given hardware specification. One item here that is specifically
required for SR-IOV for PFs, is the ``device_type`` attribute. Without this,
nova seems to assume a VF and the PciPassthroughFilter will indicate that no
hosts are available. The ``name`` field is value that we will set as a flavor
property to specify the hardware requirements.

Finally, the show scheduler configuration is the default configuration with the
addition of the ``PciPassthroughScheduler`` at the end of the list. The order
of this list matters, as they will be evaluated in order. That is, if the
``RamFilter`` removes all hosts due to lack of available memory, the
```PciPassthroughFilter`` will not even be evaluated.

Once the configuration is set on the deployment host, simply run
``kolla-ansible`` to reconfigure the cloud.

::
  kolla-ansible -i /etc/kolla/multinode-inventory reconfigure

You can validate pieces of this are working through the logs on the compute
hosts. As root, you can tail the nova-compute log in the docker volume. There
will be an entry once the host restarts nova-compute that indicates the PCIe
devices available.

::
  sudo tail -f  /var/lib/docker/volumes/kolla_logs/_data/nova/nova-compute.log

You can also verify the devices are in the database on the controller host. The
password is ``database_password`` as found in ``/etc/kolla/passwords.yml`` on
the deployment host.

::
  docker exec -it mariadb mysql -u root -p -D 'nova' -e 'select * from pci_devices where deleted_at is NULL'

Configure Neutron
~~~~~~~~~~~~~~~~~

This is only needed for virtual function support. Neutron will associate a given
VF to a port. When doing this, you must also modify the
``pci_passthrough_whitelist`` entry to identify which physical network the card
belongs to. You can also optionally specify by network device name.

::
  pci_passthrough_whitelist = {"devname": "eth2", "physical_network": "physnet1"}

.. NOTE::
  I have not implemented SR-IOV VFs in Neutron, though this appears to be the
  most documented use of SR-IOV in OpenStack at this time. See the official
  OpenStack wiki article for more details:
  https://wiki.openstack.org/wiki/SR-IOV-Passthrough-For-Networking

Configure the Flavor
~~~~~~~~~~~~~~~~~~~~

Next, we just use the openstack API client to create a new flavor and set
the PCI passthrough requirements

::
  # Create a new flavor
  openstack flavor create m1.sensor \
    --ram 8192 \
    --disk 80 \
    --vcpus 4 \
    --rxtx-factor 1

  # Specify pci-passthrough requirements
  openstack flavor set --property \
    "pci_passthrough:alias"="capture_nic:1" m1.sensor

The alias is added as metadata to the flavor and can specify a comma-seperated
set of requirements. The format is ``alias_name:quantity``, where quantity is
how many devices the flavor requires.

You should then be able to boot the server.

::
  openstack server create \
    --image fedora23 \
    --flavor m1.csos \
    --security-group default \
    --key-name dcode \
    --nic net-id=5a5c5ae8-d662-4346-acfb-bf8b69994968 \
    test-instance
