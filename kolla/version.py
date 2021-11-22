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

import git
import os
import pbr.git
import pbr.version

version_info = pbr.version.VersionInfo('kolla')
kolla_path = os.getcwd()

try:
    _ = git.Repo(kolla_path).git_dir
    git_info = pbr.git.get_git_short_sha(git_dir="{}/.git".format(kolla_path))
except git.exc.InvalidGitRepositoryError:
    git_info = None
