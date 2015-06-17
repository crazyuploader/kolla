---
# REMOVE COMMENTS BEFORE MERGE
#
# This file requires a seperate module to check if the image exists before
# blindly pulling an image. Blindly pulling will not allow us to ensure
# idempotency. A module is written in Yaodu, but it needs code review for sure.
# It was written in a few minutes. I do not particulary like it for a while lot
# of reasons
#
# https://github.com/SamYaple/yaodu/blob/master/ansible/library/docker_image_check
