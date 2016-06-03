#!/usr/bin/env python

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

import argparse
import os
import subprocess
import sys


def run_ansible_playbook_cmd(args):
    cmd = [
        "ansible-playbook",
        "-i", args.inventory,
        "-e", "@%s" % os.path.join(args.configdir, "globals.yml"),
        "-e", "@%s" % args.passwords,
    ]
    for extra_opt in args.extra_opts:
        cmd.extend(["-e", extra_opt])
    if hasattr(args, 'extra_extra_opts'):
        cmd.extend(["-e", args.extra_extra_opts])
    if args.key:
        cmd.extend(["--vault-password-file", args.key])
    if args.verbose > 0:
        cmd.append("-" + "v" * args.verbose)
    cmd.append(args.playbook)
    print("%s : %s" % (args.action, " ".join(cmd)))
    rc = subprocess.call(cmd)
    if rc != 0:
        print("Command failed: %s" % " ".join(cmd))
    return rc


def find_base_dir():
    prog_path = os.path.abspath(sys.argv[0])
    prog_base = os.path.dirname(prog_path)
    if prog_base == "/usr/bin":
        return "/usr/share/kolla"
    elif prog_base == "/usr/local/bin":
        return "/usr/local/share/kolla"
    else:
        return os.path.dirname(prog_base)


def main():
    base_dir = find_base_dir()
    parser = argparse.ArgumentParser()
    parser.add_argument("--inventory", "-i",
                        help="Specify path to ansible"
                             " inventory file (default=%(default)s)",
                        metavar="path",
                        default=os.path.join(base_dir, "ansible",
                                             "inventory", "all-in-one"))
    parser.add_argument("--configdir",
                        help="Specify path to directory with"
                             " globals.yml (default=%(default)s)",
                        metavar="path",
                        default="/etc/kolla")
    parser.add_argument("--key", "-k",
                        help="Specify path to ansible vault keyfile",
                        metavar="path")
    parser.add_argument("--tags", "-t",
                        help=("Only run playbooks and tasks tagged with"
                              " these values"),
                        metavar="tags")
    parser.add_argument("--extra", "-e",
                        help=("Set additional variables as key=value"
                              " or YAML/JSON passed to ansible-playbook"),
                        metavar="variables", default=[],
                        dest="extra_opts", action="append")
    parser.add_argument("--passwords",
                        help="Specify path to the passwords"
                             " file (default=%(default)s)",
                        metavar="path",
                        default=os.path.join("/etc/kolla", "passwords.yml"))
    parser.add_argument("--verbose", "-v",
                        help="Increase verbosity of ansible-playbook",
                        action="count", default=0)

    subparsers = parser.add_subparsers()

    prechecks_subparser = subparsers.add_parser(
        "prechecks", help="Do pre-deployment checks")
    prechecks_subparser.set_defaults(
        action="Performing pre-deployment checking")
    prechecks_subparser.add_argument(
        "--playbook", "-p",
        help="Specify path to ansible playbook file (default=%(default)s)",
        metavar="path",
        default=os.path.join(base_dir, "ansible", "prechecks.yml"))

    mariadb_recovery_subparser = subparsers.add_parser(
        "mariadb_recovery",
        help="Recover a completely stopped mariadb cluster")
    mariadb_recovery_subparser.set_defaults(
        action="Attempting to restart mariadb cluster",
        extra_extra_opts="action=deploy")
    mariadb_recovery_subparser.add_argument(
        "--playbook", "-p",
        help="Specify path to ansible playbook file (default=%(default)s)",
        metavar="path",
        default=os.path.join(base_dir, "ansible", "mariadb_recovery.yml"))

    deploy_subparser = subparsers.add_parser(
        "deploy", help="Deploy and start all kolla containers")
    deploy_subparser.set_defaults(action="Deploying playbooks",
                                  extra_extra_opts="action=deploy")
    deploy_subparser.add_argument(
        "--playbook", "-p",
        help="Specify path to ansible playbook file (default=%(default)s)",
        metavar="path",
        default=os.path.join(base_dir, "ansible", "site.yml"))

    cleanup_subparser = subparsers.add_parser(
        "cleanup", help="Cleanup containers, volumes and host")
    cleanup_subparser.set_defaults(
        action="Cleaning up containers, volumes and host")
    cleanup_subparser.add_argument(
        "--playbook", "-p",
        help="Specify path to ansible playbook file (default=%(default)s)",
        metavar="path",
        default=os.path.join(base_dir, "ansible", "cleanup.yml"))

    post_deploy_subparser = subparsers.add_parser(
        "post-deploy", help="Do post deploy on deploy node")
    post_deploy_subparser.set_defaults(
        action="Running post-deploying playbooks")
    post_deploy_subparser.add_argument(
        "--playbook", "-p",
        help="Specify path to ansible playbook file (default=%(default)s)",
        metavar="path",
        default=os.path.join(base_dir, "ansible", "post-deploy.yml"))

    pull_subparser = subparsers.add_parser(
        "pull", help=("Pull all images for containers (only pulls, no"
                      " running container changes)."))
    pull_subparser.set_defaults(
        action="Pulling docker images",
        extra_extra_opts="action=pull")
    pull_subparser.add_argument(
        "--playbook", "-p",
        help="Specify path to ansible playbook file (default=%(default)s)",
        metavar="path",
        default=os.path.join(base_dir, "ansible", "site.yml"))

    reconfigure_subparser = subparsers.add_parser(
        "reconfigure", help="Reconfigure OpenStack service")
    reconfigure_subparser.set_defaults(
        action="Reconfiguring OpenStack service",
        extra_extra_opts="action=reconfigure")
    reconfigure_subparser.add_argument(
        "--playbook", "-p",
        help="Specify path to ansible playbook file (default=%(default)s)",
        metavar="path",
        default=os.path.join(base_dir, "ansible", "site.yml"))

    cert_subparser = subparsers.add_parser(
        "certificates",
        help="Generate self-signed certificate for TLS *For Development Only*")
    cert_subparser.set_defaults(action="Generating TLS Certificates")
    cert_subparser.add_argument(
        "--playbook", "-p",
        help="Specify path to ansible playbook file (default=%(default)s)",
        metavar="path",
        default=os.path.join(base_dir, "ansible", "certificates.yml"))

    upgrade_subparser = subparsers.add_parser(
        "upgrade", help="Upgrades existing OpenStack Environment")
    upgrade_subparser.set_defaults(
        action="Upgrading OpenStack Environment",
        playbook=os.path.join(base_dir, "ansible", "site.yml"),
        extra_extra_opts="action=upgrade")
    upgrade_subparser.add_argument(
        "--playbook", "-p",
        help="Specify path to ansible playbook file (default=%(default)s)",
        metavar="path",
        default=os.path.join(base_dir, "ansible", "site.yml"))

    genconfig_subparser = subparsers.add_parser(
        "genconfig", help="Generate configuration files for enabled"
                          " OpenStack services")
    genconfig_subparser.set_defaults(
        action="Generating configuration files for enabled"
               " OpenStack services",
        extra_extra_opts="action=config")
    genconfig_subparser.add_argument(
        "--playbook", "-p",
        help="Specify path to ansible playbook file (default=%(default)s)",
        metavar="path",
        default=os.path.join(base_dir, "ansible", "site.yml"))

    args = parser.parse_args()
    return run_ansible_playbook_cmd(args)
