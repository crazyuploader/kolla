#!/usr/bin/python

import json
import os
import os.path
import shellescape
import shlex
import subprocess
import sys
import tempfile
import uuid


def run(*args):
    print ' '.join(args)

    proc = subprocess.Popen(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)

    return proc, proc.stdout

class DockerfileParser:
    def get_command(self):
        for line in self.get_line():
            if line != '' and not line.startswith('#'):
                # NB may still have a trailing comment
                yield line.split(' ', 1)

    def get_line(self):
        with open(self.filename) as f:
            complete_line=''
            for line in f:
                line = line.lstrip()
                line = line.rstrip()
                if line.endswith('\\'):
                    complete_line += line[:-1]
                else:
                    complete_line += line
                    yield complete_line
                    complete_line = ''
        yield complete_line # shouldn't have an extension on the end of the last line, but meh


    def __init__(self, filename):
        self.filename = filename
        self.fromcontainer = ''
        self.run_commands = []
        self.envs=[]

        self.saved_vars={}

        self.commands={
            'FROM': self.do_from,
            'LABEL': self.save,
            'RUN': self.do_run,
            'ADD': self.do_add,
            'COPY': self.do_copy,
            'ENV': self.do_env,
            'USER': self.save,
            'WORKDIR': self.do_workdir,
            'EXPOSE': self.save,
            'CMD': self.save,
            'MAINTAINER': self.save,
            'ENTRYPOINT': self.save,
        }

    def save(self, cmd, text):
        self.saved_vars[cmd]=text

    def do_from(self, cmd, text):
        self.fromcontainer = text

    def do_run(self, cmd, text):
        self.run_commands.append(text)

    def parse_arg_array(self, text):
        # TODO(ijw): This should understand an array of quoted strings but doesn't right now
        # (arrays starting with [ are JSON)
        text=text.lstrip().rstrip()
        return shlex.split(text)

    def do_add(self, cmd, text):
        self.run_commands.append('# ADD %s' % text)
        args=self.parse_arg_array(text)
        dest=args.pop()

        for src in args:
            self.run_commands.append(
                "if [ -d %(path_source)s ] ; then mv %(path_source)s %(dest)s ;"
                "elif [ -f %(path_source)s ] ; then mkdir -p %(dest)s || true; tar -C %(dest)s -xf %(path_source)s ;"
                "else echo 'Downloading ADD (for %(source)s) not supported yet' ; false; fi"
                % { 'source': shellescape.quote(src), 'dest': shellescape.quote(dest),
                    'path_source': shellescape.quote(os.path.join(self.hidden_mount_content, src))})

    def do_copy(self, cmd, text):
        self.run_commands.append('# COPY %s' % text)
        args=self.parse_arg_array(text)
        dest=args.pop()

        for src in args:
            self.run_commands.append('cp -rp %s %s' % (shellescape.quote(os.path.join(self.hidden_mount_content, src)), shellescape.quote(dest)))

        self.run_commands.append('# END COPY')

    def do_env(self, cmd, text):
        # This has two formats.  One is a=b c=d e=f and one is 'a b' (meaning a=b).
        # We look for '=' in the first argument to figure out which.
        args=self.parse_arg_array(text)

        if '=' in args[0]: # TODO(ijw): doesn't allow for shell quoting - probably fine
            for f in args:
                n, v=f.split('=', 1)
                self.run_commands.append('%s="%s" # ENV' % (n, v))
                self.envs.append('%s=%s' % (n, json.dumps(v)))
        else:
            n=args[0]
            v=args[1]
            self.run_commands.append('%s="%s" # ENV' % (n, v))
            self.envs.append('%s=%s' % (n, json.dumps(v)))

        # This gets passed as ENV commands to docker which knows how to interpret
        # either format


    def do_workdir(self, cmd, text):
        self.run_commands.append("cd %s # WORKDIR" % text)

    def unimplemented(self, cmd, text):
        raise Exception('Not implemented: %s' % cmd)

    def parse(self):
        for cmd, text in self.get_command():
            func = self.commands.get(cmd, self.unimplemented)

            func(cmd, text)

    def make_build_script(self):
        # Create a build directory which will contain the scripts we will
        # run to make the container
        build_dir = tempfile.mkdtemp(prefix='thing')

        buildscript = os.path.join(build_dir, self.buildscript)

        with open(buildscript, 'w') as f:

            f.write("#!/bin/sh\n\n")
            f.write("set -xe\n")

            for x in self.run_commands:
                f.write(x)
                f.write("\n")
            f.write("echo ENVIRON\n")
            f.write("env\n")
            f.write("echo ENDENVIRON")

        os.chmod(buildscript, 0755)

        return build_dir

    # Assumes: base image doesn't have a 'stuff' or 'buildstuff' dir in it
    hidden_mount_content='/stuff'
    hidden_mount_build='/buildstuff'
    buildscript = 'buildme.sh'

    def gen(self, image_label):
        build_dir = self.make_build_script()
        dockerfile_dir = os.path.abspath(os.path.dirname(self.filename))

        self.container_name = 'build'+str(uuid.uuid4())

        try:
            # Make local files available, and run the build
            gen_proc, out = run('docker', 'run',
                '--name', self.container_name,
                '-v', dockerfile_dir+':'+self.hidden_mount_content,
                '-v', build_dir+':'+self.hidden_mount_build,
                self.fromcontainer,
                os.path.join(self.hidden_mount_build, self.buildscript)
            )

            envs = []
            startenv = False
            for f in out:
                if startenv:
                    envs.append(f.rstrip())
                if "ENVIRON" in f:
                    startenv = True
                if "ENDENVIRON" in f:
                    startenv = False
                yield f.rstrip()

            gen_proc.wait()
            if gen_proc.returncode != 0:
                self.returncode = gen_proc.returncode
                return

            # Remove the build dir TODO(ijw)

            # Turn the resulting stopped container into an image with appropriate settings

            args=[]
            envdict = {}
            for env in envs:
                if "=" in env:
                    k, v = env.split("=")
                    envdict[k] = v

            for text in self.envs:
                args.append('-c')
                for k, v in envdict.iteritems():
                    if "$" + k in text:
                        text = text.replace("$" + k, v)
                args.append("ENV %s" % text)

            for n, v in self.saved_vars.items():
                args.append('-c')
                args.append("%s %s" % (n, v))

            args.append(self.container_name)
            args.append(image_label)
            commit_proc, out = run('docker', 'commit', *args)

            for f in out:
                yield f.rstrip()

            commit_proc.wait()
            if commit_proc.returncode != 0:
                self.returncode = commit_proc.returncode
                return

            self.returncode = 0

        finally:
            # TODO(ijw): clean up the container we used to build
            pass
