from subprocess import PIPE
from subprocess import Popen
from subprocess import STDOUT

def build(prefix, logger):
    proc = Popen(['tools/build-all-docker-images',
                  '--testmode',
                  '--retry 3',
                  '--prefix {}'.format(prefix)],
                 stdout=PIPE, stderr=STDOUT, bufsize=1)
    with proc.stdout:
        for line in iter(proc.stdout.readline, b''):
            logger.info(line.strip())
    proc.wait()

    # these are images that are known to not build properly
    excluded_images = ["kollaglue/centos-rdo-swift-base",
                       "kollaglue/centos-rdo-swift-object",
                       "kollaglue/centos-rdo-swift-proxy-server",
                       "kollaglue/centos-rdo-swift-container",
                       "kollaglue/centos-rdo-swift-account",
                       "kollaglue/centos-rdo-rhel-osp-base"]

    results = eval(line)

    failures = 0
    for image, result in results.iteritems():
        if image in excluded_images:
            if result is 'fail':
                continue
            failures = failures + 1
            logger.warning(">>> Expected image '%s' to fail, please update"
                        " the excluded_images in source file above if the"
                        " image build has been fixed." % image)
        else:
            if result is not 'fail':
                continue
            failures = failures + 1
            logger.critical(">>> Expected image '%s' to succeed!" % image)

    self.assertEqual(failures, 0, "%d failure(s) occurred" % failures)

