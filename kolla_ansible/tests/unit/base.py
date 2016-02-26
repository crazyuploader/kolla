from oslotest import base as oslotest_base


class TestCase(oslotest_base.BaseTestCase):
    '''All unit test should inherit from this class'''

    def setUp(self):
        super(TestCase, self).setUp()


