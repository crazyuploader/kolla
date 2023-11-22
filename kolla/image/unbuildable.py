# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# The dictionary of unbuildable images supports keys in the format:
# '<distro>+<arch>' where each component is optional and can be omitted along
# with the + separator which means that component is irrelevant. Otherwise all
# must match for skip to happen.
UNBUILDABLE_IMAGES = {
    'aarch64': {
<<<<<<< PATCH SET (6d1978 Revert "Disable build of Gnocchi containers")
        "bifrost-base",      # someone need to get upstream working first
=======
        "bifrost-base",        # someone need to get upstream working first
>>>>>>> BASE      (4e9591 Merge "Update Ceph repo name for dnf config-manager command")
        "prometheus-msteams",  # no aarch64 binary
<<<<<<< PATCH SET (6d1978 Revert "Disable build of Gnocchi containers")
        "prometheus-mtail",  # no aarch64 binary
=======
        "prometheus-mtail",    # no aarch64 binary
        "gnocchi-base",        # https://bugs.launchpad.net/kolla/+bug/2039051
>>>>>>> BASE      (4e9591 Merge "Update Ceph repo name for dnf config-manager command")
    },

    # Issues for SHA1 keys:
    # https://github.com/grafana/grafana/issues/41036
    'centos': {
<<<<<<< PATCH SET (46f760 Revert "Disable build of Gnocchi containers")
<<<<<<< PATCH SET (6d1978 Revert "Disable build of Gnocchi containers")
=======
        "bifrost-base",          # EPEL-related breakage
>>>>>>> BASE      (4e9591 Merge "Update Ceph repo name for dnf config-manager command")
=======
>>>>>>> BASE      (f92828 centos/rocky: Mark bifrost buildable)
        "hacluster-pcs",         # Missing crmsh package
        "nova-spicehtml5proxy",  # Missing spicehtml5 package
        "ovsdpdk",               # Not supported on CentOS
        "tgtd",                  # Not supported on CentOS
        "gnocchi-base",
        # https://bugs.launchpad.net/kolla/+bug/2039051
    },

    'debian': {
<<<<<<< PATCH SET (6d1978 Revert "Disable build of Gnocchi containers")
=======
        "openvswitch-netcontrold",
        # https://bugs.launchpad.net/kolla/+bug/2027668
        "gnocchi-base",
        # https://bugs.launchpad.net/kolla/+bug/2039051
>>>>>>> BASE      (4e9591 Merge "Update Ceph repo name for dnf config-manager command")
    },

    'rocky': {
<<<<<<< PATCH SET (46f760 Revert "Disable build of Gnocchi containers")
<<<<<<< PATCH SET (6d1978 Revert "Disable build of Gnocchi containers")
=======
        "bifrost-base",          # EPEL-related breakage
>>>>>>> BASE      (4e9591 Merge "Update Ceph repo name for dnf config-manager command")
=======
>>>>>>> BASE      (f92828 centos/rocky: Mark bifrost buildable)
        "hacluster-pcs",         # Missing crmsh package
        "nova-spicehtml5proxy",  # Missing spicehtml5 package
        "ovsdpdk",               # Not supported on CentOS
        "tgtd",                  # Not supported on CentOS
        "gnocchi-base",
        # https://bugs.launchpad.net/kolla/+bug/2039051
    },

    'ubuntu': {
<<<<<<< PATCH SET (6d1978 Revert "Disable build of Gnocchi containers")
        "collectd",              # Missing collectd-core package
        "telegraf",              # Missing collectd-core package
=======
        "gnocchi-base",
        # https://bugs.launchpad.net/kolla/+bug/2039051
>>>>>>> BASE      (4e9591 Merge "Update Ceph repo name for dnf config-manager command")
    },

    'ubuntu+aarch64': {
        "barbican-base",  # https://github.com/unbit/uwsgi/issues/2434
    },

    'centos+aarch64': {
<<<<<<< PATCH SET (6d1978 Revert "Disable build of Gnocchi containers")
        "telegraf",       # no binary package
=======
        "telegraf",      # no binary package
>>>>>>> BASE      (4e9591 Merge "Update Ceph repo name for dnf config-manager command")
    },
}
