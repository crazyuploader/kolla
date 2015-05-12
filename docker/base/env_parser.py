#!/usr/bin/env python

#The MIT License (MIT)
#
#Copyright (c) 2015 Sam Yaple
#
#Permission is hereby granted, free of charge, to any person obtaining a copy
#of this software and associated documentation files (the "Software"), to deal
#in the Software without restriction, including without limitation the rights
#to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
#copies of the Software, and to permit persons to whom the Software is
#furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all
#copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
#IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
#FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
#AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
#LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
#OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
#SOFTWARE.

import os
import json
import ConfigParser

PREFIX = 'KOLLA_DYNAMIC_'

def convert_json_to_dict(json_, var):
    try:
        dict_ = json.loads(json_)
    except ValueError:
        msg = 'Could not decode json in "' + var + '" variable'
        raise Exception(msg)

    return dict_

def main():
    configs = dict()

    prefix = os.getenv('DYNAMIC_PREFIX', PREFIX)
    filepaths = os.getenv(prefix + 'PATHS')

    if not filepaths:
        """ Could not find KOLLA_DYNAMIC_PATHS variable. Falling back to
            crudini configuration and quietly exiting
        """
        return 0

    filepaths = convert_json_to_dict(filepaths, prefix + 'PATHS')


    for k, v in os.environ.items():
        try:
            name = k.split(prefix)[1]
        except IndexError:
            continue

        if name not in filepaths:
            continue

        config = ConfigParser.RawConfigParser()

        filename = filepaths[name]

        config_dict = convert_json_to_dict(v, prefix + name)

        for section, w in config_dict.items():
            for key, value in w.items():
                if section.upper() == "DEFAULT":
                    section = section.upper()
                else:
                    try:
                        config.add_section(section)
                    except ConfigParser.DuplicateSectionError:
                        pass

                config.set(section, key, value)

        with open(filename, 'wb') as f:
                config.write(f)

if __name__ == '__main__':
    main()
