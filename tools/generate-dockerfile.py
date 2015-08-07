#!/usr/bin/env python
from jinja2 import Environment, FileSystemLoader
import optparse


class Generator():

    def __init__(self, options):
        self.tempdir = options.tempdir
        self.templates_dir = options.templates_dir
        self.os = options.os
        self.service = options.service
        self.install_type = options.install_type

    def generate(self):
        tempLoader = FileSystemLoader(self.templates_dir)
        env = Environment(loader=tempLoader)
        template = env.get_template(self.service)
        out = template.render(base_distro=self.os,
                              install_type=self.install_type)
        outFileName = self.tempdir + '/Dockerfile'
        with open(outFileName, 'w') as f:
            f.write(out)


def main():
    p = optparse.OptionParser()
    p.add_option('--tempdir')
    p.add_option('--templates_dir')
    p.add_option('--os', default="centos")
    p.add_option('--service', default="keystone")
    p.add_option('--install_type', default="binary")
    options, arguments = p.parse_args()
    generator = Generator(options)
    generator.generate()

if __name__ == '__main__':
    main()
