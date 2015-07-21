import images


class CentosSourceTest(images.ImagesTest):

    def test_centos_source(self):
        images.build('centos-source-')
