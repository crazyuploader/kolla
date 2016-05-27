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

import threading


class Barrier(object):
    """Barrier that blocks waiting threads until value is zero (or less).

    Simpler version of what is in python 3.2+

    https://docs.python.org/3/library/threading.html#barrier-objects
    """

    def __init__(self, initial_value):
        self._cond = threading.Condition()
        self._value = max(0, initial_value)

    @property
    def value(self):
        return self._value

    def decrement(self):
        with self._cond:
            self._value = max(0, self._value - 1)
            self._cond.notify_all()

    def wait(self):
        with self._cond:
            while self._value > 0:
                # Use a small timeout so that keyboard interrupts get
                # processed correctly (this is a known bug in python 2.7).
                self._cond.wait(0.1)
