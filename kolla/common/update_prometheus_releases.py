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

import json
import os
from packaging import version
import requests


# check if we run from the kolla/common directory
if os.getcwd().split("/")[-1] != "common":
    print("Please run this script from the kolla/common directory")
    exit(1)


def get_github_latest_release(repo_path) -> str:
    url = f"{repo_path}releases/latest"
    try:
        r = requests.get(url, headers={
            "Content-Type": "application/vnd.github.v3+json"},
            timeout=10)
    except requests.exceptions.RequestException as e:
        print(f"Failed to get {url}: {e}")
        release = "ERROR"
        return release
    release = r.url.split("/")[-1]
    if release in ["releases", "latest"]:
        print(f"Failed to get release for {repo_path}")
        release = "ERROR"
        return release

    return release


sources_path = "sources.json"
with open(sources_path, "r") as f:
    sources = json.load(f)

prometheus_repos = {k: v for k, v in sources.items()
                    if k.startswith("prometheus")}
for component, details in prometheus_repos.items():
    print(f"Component: {component}")
    location = details.get("location", "")
    location = location.split('releases')[0]
    release = get_github_latest_release(location)
    # check if the release is newer than the current release
    # if it is, update the version
    if release not in ["releases", "latest", "ERROR"]:
        current_version = details.get("version", "")
        try:
            if version.parse(release) > version.parse(current_version):
                print(f"Updating {component} from {current_version} \
                       to {release}")
                sources[component]["version"] = release
                print(sources[component]["version"])
            else:
                print(f"Keeping {component} at {current_version}")
        except version.InvalidVersion:
            print(f"ERROR: Failed to parse versions for \
                   {component}, not updating")
    else:
        print(f"Failed to get release for {component}")

with open("sources.json", "w") as f:
    json.dump(sources, f, indent=4, separators=(',', ': '))
