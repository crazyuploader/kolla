import json
import shutil
import os

with open('/opt/kolla/config.json') as config_file:
    config = json.load(config_file)

CMD = "/usr/bin/neutron-openvswitch-agent"

for file in config:
    try:
        os.makedirs(os.path.dirname(config[file]['dest']))
        print '"%s" directory not found, creating it...' %os.path.dirname(config[file]['dest'])
    except OSError:
        print '"%s" found' %os.path.dirname(config[file]['dest'])
    try:
        shutil.copy(config[file]['source'], config[file]['dest'])
        print 'COPYING config file "%s" to "%s"' %(config[file]['source'], config[file]['dest'])
        CMD = CMD + " --config-file " + config[file]['dest']
    except IOError:
        print 'SKIPPING config "%s".  Since it was not mounted into "%s"' %(config[file]['dest'], config[file]['source'])
    uid = shutil._get_uid(config[file]['owner'])
    gid = shutil._get_gid(config[file]['owner'])
    try:
        os.chown(config[file]['dest'], uid, gid)
        os.chmod(config[file]['dest'], int(config[file]['perm']))
    except OSError:
        pass

os.system(CMD)
